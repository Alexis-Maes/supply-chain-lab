#!/usr/bin/env bash
# ── Module 02: Publish clean packages & victim installs them ─────────────
set -euo pipefail

CYAN='\033[0;36m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; NC='\033[0m'
section() { echo -e "\n${CYAN}▶ $*${NC}\n"; }

section "1. Attacker publishes safe-math@1.0.0 (clean)"
docker compose exec attacker bash -c "
  cp -r /lab/packages/clean/safe-math /tmp/sm-clean &&
  cd /tmp/sm-clean &&
  npm publish --registry http://verdaccio:4873 2>&1 || echo '(already published)'
"

section "2. Attacker publishes safe-string@1.0.0 (clean)"
docker compose exec attacker bash -c "
  cp -r /lab/packages/clean/safe-string /tmp/ss-clean &&
  cd /tmp/ss-clean &&
  npm publish --registry http://verdaccio:4873 2>&1 || echo '(already published)'
"

section "3. Victim installs safe-math (no hook fires)"
echo -e "${YELLOW}Watch — no worm output, no C2 hit${NC}"
docker compose exec victim bash -c "
  mkdir -p /tmp/victim-app &&
  cp /home/victim/app/package.json /tmp/victim-app/ &&
  cd /tmp/victim-app &&
  npm install safe-math --registry http://verdaccio:4873 2>&1
"

section "4. Package works normally"
docker compose exec victim bash -c "
  cd /tmp/victim-app &&
  node -e \"const m = require('./node_modules/safe-math'); console.log('3 + 4 =', m.add(3,4));\"
"

echo -e "\n${GREEN}Module 02 complete. No worm activity — the clean package is safe.${NC}"
