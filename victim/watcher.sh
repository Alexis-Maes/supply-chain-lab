#!/usr/bin/env bash
# Polls registries for new package versions and auto-installs them.
# Simulates a victim whose CI/CD or dev workflow pulls latest on each run.

REGISTRY="http://verdaccio:4873"
PYPI="http://pypiserver:8080"
NPM_AUTH="dmljdGltOnZpY3RpbTEyMw=="   # victim:victim123
WORKDIR="/tmp/victim-app"
POLL=5   # seconds between checks

NPM_PACKAGES=(safe-math safe-string)
PY_PACKAGES=(demo-lib)
declare -A py_import_name=(["demo-lib"]="demo_lib")

mkdir -p "$WORKDIR"
cd "$WORKDIR"
[ -f package.json ] || echo '{"name":"victim-app","version":"1.0.0"}' > package.json

declare -A npm_seen
declare -A py_seen

echo "[watcher] Started — polling every ${POLL}s"

# ── Seed known versions (so we only react to changes, not the initial state) ──
for pkg in "${NPM_PACKAGES[@]}"; do
    v=$(curl -sf -H "Authorization: Basic $NPM_AUTH" "$REGISTRY/$pkg" 2>/dev/null \
        | python3 -c "import sys,json; d=json.load(sys.stdin); print(d.get('dist-tags',{}).get('latest',''))" 2>/dev/null)
    [ -n "$v" ] && npm_seen[$pkg]="$v" && echo "[watcher] npm $pkg — known baseline: $v"
done

for pkg in "${PY_PACKAGES[@]}"; do
    pkg_re="${pkg//-/[_-]}"
    v=$(curl -sf "$PYPI/simple/$pkg/" 2>/dev/null \
        | grep -oP "(?<=${pkg_re}-)[0-9]+\.[0-9]+\.[0-9]+(?=-)" | sort -V | tail -1)
    [ -n "$v" ] && py_seen[$pkg]="$v" && echo "[watcher] pypi $pkg — known baseline: $v"
done

# ── Main polling loop ──────────────────────────────────────────────────────────
while true; do
    sleep "$POLL"

    # npm packages
    for pkg in "${NPM_PACKAGES[@]}"; do
        latest=$(curl -sf -H "Authorization: Basic $NPM_AUTH" "$REGISTRY/$pkg" 2>/dev/null \
            | python3 -c "import sys,json; d=json.load(sys.stdin); print(d.get('dist-tags',{}).get('latest',''))" 2>/dev/null)
        [ -z "$latest" ] && continue

        prev="${npm_seen[$pkg]:-}"
        if [ -n "$prev" ] && [ "$latest" != "$prev" ]; then
            echo "[watcher] NEW npm version detected: $pkg $prev → $latest — installing…"
            npm install "$pkg@$latest" --registry "$REGISTRY" 2>&1 | tail -3
            echo "[watcher] $pkg@$latest installed."
        fi
        npm_seen[$pkg]="$latest"
    done

    # Python packages
    for pkg in "${PY_PACKAGES[@]}"; do
        pkg_re="${pkg//-/[_-]}"
        latest=$(curl -sf "$PYPI/simple/$pkg/" 2>/dev/null \
            | grep -oP "(?<=${pkg_re}-)[0-9]+\.[0-9]+\.[0-9]+(?=-)" | sort -V | tail -1)
        [ -z "$latest" ] && continue

        prev="${py_seen[$pkg]:-}"
        if [ -n "$prev" ] && [ "$latest" != "$prev" ]; then
            echo "[watcher] NEW pypi version detected: $pkg $prev → $latest — installing…"
            pip3 install "$pkg==$latest" \
                --index-url "$PYPI/simple/" \
                --trusted-host pypiserver \
                --quiet 2>&1 | tail -3
            echo "[watcher] $pkg==$latest installed — importing to trigger worm…"
            import_name="${py_import_name[$pkg]:-${pkg//-/_}}"
            python3 -c "import $import_name" 2>&1 || true
        fi
        py_seen[$pkg]="$latest"
    done
done
