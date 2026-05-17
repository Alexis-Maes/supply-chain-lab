#!/usr/bin/env bash
set -euo pipefail

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; CYAN='\033[0;36m'; NC='\033[0m'
info()    { echo -e "${CYAN}[reset]${NC} $*"; }
success() { echo -e "${GREEN}[reset]${NC} $*"; }
warn()    { echo -e "${YELLOW}[reset]${NC} $*"; }

info "Tearing down all containers and volumes …"
docker compose down -v --remove-orphans
success "All containers and volumes removed"

info "Rebuilding images …"
docker compose build --quiet
success "Images rebuilt"

info "Re-initialising the lab …"
bash setup.sh
