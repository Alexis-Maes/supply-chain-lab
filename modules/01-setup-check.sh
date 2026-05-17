#!/usr/bin/env bash
# ── Module 01: Setup check & airgap demo ─────────────────────────────────
set -euo pipefail

CYAN='\033[0;36m'; GREEN='\033[0;32m'; RED='\033[0;31m'; NC='\033[0m'
section() { echo -e "\n${CYAN}▶ $*${NC}\n"; }

section "1. All services running?"
docker compose ps

section "2. Verdaccio (npm registry) — health ping"
docker compose exec attacker wget -qO- http://verdaccio:4873/-/ping && echo ""

section "3. pypiserver (PyPI) — health check"
docker compose exec attacker wget -qO- http://pypiserver:8080/health/ && echo ""

section "4. AIRGAP DEMO — can we reach the real internet?"
echo -e "${RED}Trying to reach registry.npmjs.org from inside the lab…${NC}"
if docker compose exec attacker curl -sf --max-time 3 https://registry.npmjs.org/safe-math > /dev/null 2>&1; then
  echo -e "${RED}[FAIL] Reached the real internet — airgap not working!${NC}"
else
  echo -e "${GREEN}[OK] Connection refused / timed out — airgap is enforced ✓${NC}"
fi

section "5. Packages available in our private registry"
docker compose exec attacker curl -sf \
  -H "Authorization: Basic YXR0YWNrZXI6YXR0YWNrZXIxMjM=" \
  http://verdaccio:4873/-/all | python3 -m json.tool | grep '"name"' || true

echo -e "\n${GREEN}Module 01 complete.${NC}"
