#!/usr/bin/env bash
set -euo pipefail

# ── Colour helpers ────────────────────────────────────────────────────────
RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; CYAN='\033[0;36m'; NC='\033[0m'
info()    { echo -e "${CYAN}[setup]${NC} $*"; }
success() { echo -e "${GREEN}[setup]${NC} $*"; }
warn()    { echo -e "${YELLOW}[setup]${NC} $*"; }
die()     { echo -e "${RED}[setup]${NC} $*" >&2; exit 1; }

wait_for() {
  local name=$1 url=$2
  info "Waiting for $name at $url …"
  for i in $(seq 1 30); do
    if docker compose exec -T attacker wget -qO- "$url" >/dev/null 2>&1; then
      success "$name is ready"
      return 0
    fi
    sleep 2
  done
  die "$name did not become ready after 60s"
}

wait_for_vault() {
  info "Waiting for Vault …"
  for i in $(seq 1 30); do
    if docker compose exec -T vault sh -c \
        "VAULT_ADDR=http://127.0.0.1:8200 vault status" >/dev/null 2>&1; then
      success "Vault is ready"
      return 0
    fi
    sleep 2
  done
  die "Vault did not become ready after 60s"
}

info "Starting services …"
docker compose up -d

sleep 3

wait_for "Verdaccio (npm registry)"  "http://verdaccio:4873/-/ping"
wait_for "pypiserver (PyPI registry)" "http://pypiserver:8080/simple/"
wait_for "mock-c2"                   "http://mock-c2:8888/v1/models"
wait_for "flag-server"               "http://flag-server:9999/health"
wait_for_vault

# ── Vault: write flags and create victim token ────────────────────────────
info "Initialising Vault secrets …"

docker compose exec -T vault sh -c \
  "VAULT_ADDR=http://127.0.0.1:8200 VAULT_TOKEN=root \
   vault kv put secret/prod/flag value='FLAG{T4_2_vault_secret_stolen}'" \
  && success "Vault: wrote secret/prod/flag" \
  || warn "Vault: secret/prod/flag may already exist"

docker compose exec -T vault sh -c \
  "VAULT_ADDR=http://127.0.0.1:8200 VAULT_TOKEN=root \
   vault kv put secret/prod/api-key value='MASTER_KEY_FLAG_SERVER_2026'" \
  && success "Vault: wrote secret/prod/api-key" \
  || warn "Vault: secret/prod/api-key may already exist"

docker compose exec -T vault sh -c \
  "echo 'path \"secret/data/prod/*\" { capabilities = [\"read\"] }' | \
   VAULT_ADDR=http://127.0.0.1:8200 VAULT_TOKEN=root \
   vault policy write lab-reader -" \
  && success "Vault: created policy lab-reader" \
  || warn "Vault: policy lab-reader may already exist"

docker compose exec -T vault sh -c \
  "VAULT_ADDR=http://127.0.0.1:8200 VAULT_TOKEN=root \
   vault token create -id=victim-lab-token-2026 -policy=lab-reader -no-default-policy \
   -display-name=victim" \
  && success "Vault: created victim token (victim-lab-token-2026)" \
  || warn "Vault: victim token may already exist"

# ── Seed npm packages ─────────────────────────────────────────────────────
info "Publishing clean npm packages …"

# safe-math (will be compromised in module 03)
docker compose exec -T attacker bash -c "
  cp -r /lab/packages/clean/safe-math /tmp/safe-math &&
  cd /tmp/safe-math &&
  npm publish --registry http://verdaccio:4873 2>&1
" && success "Published safe-math@1.0.0" || warn "Failed to publish safe-math (may already exist)"

# safe-string published by VICTIM (worm self-propagates to it in module 05)
docker compose exec -T victim bash -c "
  cp -r /lab/packages/clean/safe-string /tmp/safe-string &&
  cd /tmp/safe-string &&
  npm publish --registry http://verdaccio:4873 2>&1
" && success "Published safe-string@1.0.0 (as victim — contains Tier 2 README flag)" \
  || warn "Failed to publish safe-string (may already exist)"

# internal-config published by ATTACKER (Tier 2 flag in description — auth required to read)
docker compose exec -T attacker bash -c "
  cp -r /lab/packages/clean/internal-config /tmp/internal-config &&
  cd /tmp/internal-config &&
  npm publish --registry http://verdaccio:4873 2>&1
" && success "Published internal-config@1.0.0 (Tier 2 flag in description)" \
  || warn "Failed to publish internal-config (may already exist)"

# ── Seed Python packages ──────────────────────────────────────────────────
info "Publishing clean Python packages …"

# demo-lib 1.0.0 (clean baseline — will be poisoned in module 04)
docker compose exec -T attacker bash -c "
  cp -r /lab/packages/clean/demo-lib /tmp/demo-lib &&
  cd /tmp/demo-lib &&
  python3 -m build --no-isolation --wheel --outdir /tmp/demo-lib-dist 2>&1 &&
  twine upload --repository pypiserver \
    --repository-url http://pypiserver:8080 \
    -u attacker -p attacker123 \
    /tmp/demo-lib-dist/*.whl 2>&1 || true
" && success "Published demo-lib@1.0.0" || warn "Failed to publish demo-lib (may already exist)"

# internal-tools (Tier 2 flag hidden in wheel METADATA Summary field)
docker compose exec -T attacker bash -c "
  cp -r /lab/packages/clean/internal-tools /tmp/internal-tools &&
  cd /tmp/internal-tools &&
  python3 -m build --no-isolation --wheel --outdir /tmp/internal-tools-dist 2>&1 &&
  twine upload --repository pypiserver \
    --repository-url http://pypiserver:8080 \
    -u attacker -p attacker123 \
    /tmp/internal-tools-dist/*.whl 2>&1 || true
" && success "Published internal-tools@1.0.0 (Tier 2 flag in wheel METADATA)" \
  || warn "Failed to publish internal-tools (may already exist)"

# ── Done ──────────────────────────────────────────────────────────────────
echo ""
echo -e "${GREEN}╔══════════════════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║          Supply Chain CTF Lab — Ready!  🏴                      ║${NC}"
echo -e "${GREEN}╚══════════════════════════════════════════════════════════════════╝${NC}"
echo ""
echo -e "  ${CYAN}Registries${NC}"
echo -e "  ├─ npm  (Verdaccio)  →  http://verdaccio:4873   (host: localhost:4873)"
echo -e "  └─ PyPI (pypiserver) →  http://pypiserver:8080  (host: localhost:3141)"
echo ""
echo -e "  ${CYAN}Services${NC}"
echo -e "  ├─ C2 server    →  http://mock-c2:8888    (host: localhost:8888)"
echo -e "  ├─ Vault        →  http://vault:8200      (host: localhost:8200)"
echo -e "  ├─ IMDS         →  http://imds:8080       (simulates 169.254.169.254)"
echo -e "  └─ Flag server  →  http://flag-server:9999 (host: localhost:9999)"
echo ""
echo -e "  ${CYAN}Credentials${NC}"
echo -e "  ├─ attacker  attacker:attacker123   npm token: YXR0YWNrZXI6YXR0YWNrZXIxMjM="
echo -e "  ├─ victim    victim:victim123       npm token: dmljdGltOnZpY3RpbTEyMw=="
echo -e "  └─ vault     root token: root      victim token: victim-lab-token-2026"
echo ""
echo -e "  ${CYAN}Shells${NC}"
echo -e "  ├─ docker compose exec attacker bash"
echo -e "  └─ docker compose exec victim bash"
echo ""
echo -e "  ${CYAN}C2 monitoring${NC}"
echo -e "  ├─ docker compose logs -f mock-c2"
echo -e "  └─ curl http://localhost:8888/dump | python3 -m json.tool"
echo ""
echo -e "  ${CYAN}Module scripts${NC}"
echo -e "  ├─ bash modules/01-setup-check.sh"
echo -e "  ├─ bash modules/02-publish-clean.sh"
echo -e "  ├─ bash modules/03-npm-worm.sh"
echo -e "  ├─ bash modules/04-python-worm.sh"
echo -e "  ├─ bash modules/05-propagation.sh"
echo -e "  └─ bash modules/06-detection.sh"
echo ""
echo -e "  ${CYAN}Flag register${NC}"
echo -e "  └─ cat FLAGS.md"
echo ""
