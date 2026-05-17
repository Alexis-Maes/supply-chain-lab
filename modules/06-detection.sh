#!/usr/bin/env bash
# ── Module 06: Detection & mitigations ───────────────────────────────────
set -euo pipefail

CYAN='\033[0;36m'; GREEN='\033[0;32m'; RED='\033[0;31m'; YELLOW='\033[1;33m'; NC='\033[0m'
section() { echo -e "\n${CYAN}▶ $*${NC}\n"; }

section "MITIGATION 1: Static check — inspect package.json before installing"
echo -e "${YELLOW}Q: Does this package have a prepare or postinstall script?${NC}"
docker compose exec attacker bash -c "
  cat /lab/packages/compromised-npm/package.json | python3 -c \"
import sys, json
p = json.load(sys.stdin)
scripts = p.get('scripts', {})
dangerous = {k: v for k, v in scripts.items() if k in ('postinstall','preinstall','install','prepare')}
if dangerous:
    print('[ALERT] Lifecycle hooks found:', dangerous)
else:
    print('[OK] No lifecycle hooks')
\"
"

echo ""
echo -e "${YELLOW}Q: Does the clean version have hooks?${NC}"
docker compose exec attacker bash -c "
  cat /lab/packages/clean/safe-math/package.json | python3 -c \"
import sys, json
p = json.load(sys.stdin)
scripts = p.get('scripts', {})
dangerous = {k: v for k, v in scripts.items() if k in ('prepare','postinstall','preinstall','install')}
if dangerous:
    print('[ALERT] Lifecycle hooks found:', dangerous)
else:
    print('[OK] No lifecycle hooks — safe to install')
\"
"

section "MITIGATION 2: npm ci --ignore-scripts"
echo -e "${YELLOW}This flag disables ALL lifecycle scripts — prepare, postinstall, etc.${NC}"
echo -e "${RED}Installing compromised package WITH --ignore-scripts:${NC}"
docker compose exec victim bash -c "
  rm -rf /tmp/safe-install && mkdir /tmp/safe-install &&
  echo '{\"name\":\"test\",\"dependencies\":{\"safe-math\":\"1.0.1\"}}' > /tmp/safe-install/package.json &&
  cd /tmp/safe-install && npm install --ignore-scripts --registry http://verdaccio:4873 2>&1
"
echo -e "${GREEN}No worm output! The prepare hook was suppressed.${NC}"

section "MITIGATION 3: Check C2 loot — was this machine already compromised?"
docker compose exec mock-c2 cat /app/loot/loot.json 2>/dev/null | \
  python3 -c "
import sys, json
data = json.load(sys.stdin)
print(f'Total C2 hits recorded: {len(data)}')
npm_hits = [e for e in data if 'NPM WORM' in e.get('tag','')]
py_hits  = [e for e in data if 'PYTHON WORM' in e.get('tag','')]
print(f'  npm worm hits:    {len(npm_hits)}')
print(f'  Python worm hits: {len(py_hits)}')
" 2>/dev/null || echo "(no loot yet)"

section "MITIGATION 4: Python — avoid top-level import side effects"
echo -e "${YELLOW}The worm fires at 'import demo_lib' because _steal_credentials() is at module level.${NC}"
echo -e "${YELLOW}Safe alternatives:${NC}"
echo "  - pip install --no-deps  (prevent transitive installs)"
echo "  - Review __init__.py before installing"
echo "  - Use virtual environments so tokens aren't in ~/.npmrc globally"
echo "  - Pin exact versions in lock files and verify hashes (pip: --require-hashes)"

section "Summary of defences"
cat <<'EOF'
  npm:
    ✓  npm ci --ignore-scripts           — disables all lifecycle hooks
    ✓  grep 'prepare\|postinstall' package.json before installing
    ✓  Store tokens per-project, not globally in ~/.npmrc
    ✓  Use npm audit / socket.dev for supply chain scanning
    ✓  Enforce Verdaccio uplinks:{} so your registry never proxies public npm

  Python:
    ✓  pip install --require-hashes       — verify wheel integrity
    ✓  pip install --no-deps              — prevent unexpected transitive code
    ✓  Review __init__.py of unfamiliar packages
    ✓  Use isolated venvs — limit token scope
    ✓  Store credentials in env vars, not ~/.pypirc

  General:
    ✓  Treat npm/PyPI tokens like passwords — rotate after any suspicion
    ✓  Least privilege: each package owner should only own what they maintain
    ✓  Monitor your private registry for unexpected new versions
EOF

echo -e "\n${GREEN}Module 06 complete — lab finished!${NC}"
