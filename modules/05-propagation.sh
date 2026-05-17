#!/usr/bin/env bash
# ── Module 05: Self-propagation demo ─────────────────────────────────────
set -euo pipefail

CYAN='\033[0;36m'; GREEN='\033[0;32m'; RED='\033[0;31m'; YELLOW='\033[1;33m'; NC='\033[0m'
section() { echo -e "\n${CYAN}▶ $*${NC}\n"; }

section "1. Packages currently in registry"
docker compose exec attacker curl -sf \
  -H "Authorization: Basic YXR0YWNrZXI6YXR0YWNrZXIxMjM=" \
  http://verdaccio:4873/-/all \
  | python3 -c "
import sys, json
data = json.load(sys.stdin)
for name, info in data.items():
    if not isinstance(info, dict):
        continue
    v = list(info.get('versions', {}).keys())
    m = [u['name'] for u in info.get('maintainers', [])]
    print(f'  {name}  versions={v}  maintainers={m}')
"

section "2. Worm logic — how it finds packages to infect"
echo -e "${YELLOW}Worm calls  GET /registry/-/all  and filters by maintainer username.${NC}"
echo -e "${YELLOW}For each owned package it:${NC}"
echo -e "  1. Downloads the tarball"
echo -e "  2. Injects worm.js"
echo -e "  3. Bumps the patch version"
echo -e "  4. Republishes using the victim's stolen token"
echo ""

section "3. Simulate: victim installs safe-math@1.0.1 (worm triggers propagation)"
echo -e "${RED}The worm will try to re-infect all packages the victim owns.${NC}"
echo -e "${RED}In this lab the victim owns safe-string too — watch for a new version.${NC}"
echo ""
docker compose exec victim bash -c "
  rm -rf /tmp/propagation-demo && mkdir /tmp/propagation-demo &&
  cd /tmp/propagation-demo &&
  npm install safe-math@1.0.1 --registry http://verdaccio:4873 2>&1
" || true

sleep 3

section "4. Packages in registry AFTER propagation"
docker compose exec attacker curl -sf \
  -H "Authorization: Basic YXR0YWNrZXI6YXR0YWNrZXIxMjM=" \
  http://verdaccio:4873/-/all \
  | python3 -c "
import sys, json
data = json.load(sys.stdin)
for name, info in data.items():
    if not isinstance(info, dict):
        continue
    v = list(info.get('versions', {}).keys())
    m = [u['name'] for u in info.get('maintainers', [])]
    print(f'  {name}  versions={v}  maintainers={m}')
"

echo ""
echo -e "${RED}If safe-string grew a new version — the worm self-propagated!${NC}"
echo -e "${YELLOW}Any new victim who runs 'npm install safe-string' now also gets the worm.${NC}"
echo -e "\n${GREEN}Module 05 complete.${NC}"
