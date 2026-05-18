#!/usr/bin/env bash
# ══════════════════════════════════════════════════════════════════════════════
#  Hackstral — Briefing
# ══════════════════════════════════════════════════════════════════════════════

# ── Color palette ─────────────────────────────────────────────────────────────
ORANGE=$'\033[38;5;208m'
ORANGE_B=$'\033[38;5;214m'
RED=$'\033[38;5;196m'
GREEN=$'\033[38;5;46m'
CYAN=$'\033[38;5;51m'
PURPLE=$'\033[38;5;99m'
YELLOW=$'\033[38;5;226m'
GRAY=$'\033[38;5;242m'
WHITE=$'\033[38;5;255m'
BOLD=$'\033[1m'
DIM=$'\033[2m'
NC=$'\033[0m'

typewrite() {
  local text="$1" delay="${2:-0.005}"
  for ((i=0; i<${#text}; i++)); do
    printf '%s' "${text:$i:1}"
    sleep "$delay"
  done
  echo
}

boot_line() {
  sleep 0.07
  printf "  ${GREEN}[  OK  ]${NC}  ${GRAY}%s${NC}\n" "$1"
}

progress() {
  local label="$1"
  printf "  ${GRAY}%-36s${NC}" "$label"
  for ((i=0; i<24; i++)); do
    printf "${ORANGE}▓${NC}"
    sleep 0.025
  done
  printf "  ${GREEN}DONE${NC}\n"
}

glitch() {
  local text="$1"
  local chars='!#@^&*<>[]{}~?|='
  local len=${#text}
  for ((r=0; r<4; r++)); do
    printf '\r  '
    for ((j=0; j<len; j++)); do
      printf "${RED}%s${NC}" "${chars:$((RANDOM % ${#chars})):1}"
    done
    sleep 0.05
  done
  printf "\r  ${ORANGE_B}${BOLD}%s${NC}\n" "$text"
}

pause() {
  echo ""
  printf "${GRAY}  ────────────────────────────────────────────────────${NC}\n"
  printf "  ${ORANGE}▶${NC} ${GRAY}press ENTER to continue${NC}"
  read -r
  echo ""
}

header() {
  local title="$1" num="${2:-0}" total="${3:-7}"
  echo ""
  printf "${ORANGE}  ╔══════════════════════════════════════════════════════╗${NC}\n"
  printf "${ORANGE}  ║  ${GRAY}%02d/%02d${NC}${ORANGE}   ${BOLD}${CYAN}%-44s${NC}${ORANGE}║${NC}\n" "$num" "$total" "$title"
  printf "${ORANGE}  ╚══════════════════════════════════════════════════════╝${NC}\n"
  echo ""
}

# ── Section 0: Boot sequence ───────────────────────────────────────────────────
clear
echo ""
sleep 0.1

printf "  ${ORANGE}${BOLD}HACKSTRAL${NC}  ${GRAY}v1.0 — initializing...${NC}\n\n"

boot_line "Mounting isolated bridge network"
boot_line "Spawning docker environment (8 containers)"
boot_line "Seeding verdaccio npm registry     :4873"
boot_line "Seeding pypiserver PyPI registry   :8080"
boot_line "Booting victim machine (Ubuntu 22.04)"
boot_line "Starting mock-c2 on :8888"
boot_line "HashiCorp Vault initialized on :8200"
boot_line "Flag server armed on :9999"
echo ""
progress "Placing 12 flags across environment  "
echo ""
sleep 0.2

echo ""
echo -e "                        ${GRAY}— welcome to —${NC}"
echo ""
echo -e "${BOLD}"
echo -e "\033[38;5;226m  ██╗  ██╗ █████╗  ██████╗██╗  ██╗███████╗████████╗██████╗  █████╗ ██╗     ${NC}"
echo -e "\033[38;5;220m  ██║  ██║██╔══██╗██╔════╝██║ ██╔╝██╔════╝╚══██╔══╝██╔══██╗██╔══██╗██║     ${NC}"
echo -e "\033[38;5;214m  ███████║███████║██║     █████╔╝ ███████╗   ██║   ██████╔╝███████║██║     ${NC}"
echo -e "\033[38;5;208m  ██╔══██║██╔══██║██║     ██╔═██╗ ╚════██║   ██║   ██╔══██╗██╔══██║██║     ${NC}"
echo -e "\033[38;5;202m  ██║  ██║██║  ██║╚██████╗██║  ██╗███████║   ██║   ██║  ██║██║  ██║███████╗${NC}"
echo -e "\033[38;5;196m  ╚═╝  ╚═╝╚═╝  ╚═╝ ╚═════╝╚═╝  ╚═╝╚══════╝   ╚═╝   ╚═╝  ╚═╝╚═╝  ╚═╝╚══════╝${NC}"
echo ""
echo -e "              ${GRAY}Supply Chain Attack  —  CTF Edition${NC}"
echo ""
sleep 0.2

printf "  ${RED}[CLASSIFIED]${NC}  "
sleep 0.12
printf "${ORANGE}[v1.0]${NC}  "
sleep 0.12
printf "${CYAN}[AIRGAPPED]${NC}  "
sleep 0.12
printf "${GREEN}[DOCKER]${NC}  "
sleep 0.12
printf "${PURPLE}[HACKSTRAL CTF]${NC}\n"

pause

# ── Section 1: Situation ───────────────────────────────────────────────────────
clear
header "SITUATION // REAL-WORLD CONTEXT" 1 7

typewrite "  A poisoned npm package is quietly published to a private" 0.005
typewrite "  Verdaccio registry. It looks identical to a legitimate package." 0.005
typewrite "  Developers install it without suspicion." 0.005
sleep 0.25
echo ""
typewrite "  The package runs a hidden postinstall hook." 0.005
typewrite "  Credentials are exfiltrated. Cloud tokens are stolen." 0.005
typewrite "  The attacker pivots into internal infrastructure." 0.005
sleep 0.25
echo ""
glitch "This is a supply chain attack."
echo ""
sleep 0.2
echo -e "  ${GRAY}Today, you reproduce it — in a fully isolated lab environment.${NC}"
echo -e "  ${GRAY}No real systems are at risk. Everything runs in Docker.${NC}"

pause

# ── Section 2: Architecture ────────────────────────────────────────────────────
clear
header "TARGET ENVIRONMENT // 8 CONTAINERS" 2 7

echo -e "  ${ORANGE}${BOLD}ATTACKER${NC}                        ${CYAN}${BOLD}REGISTRIES${NC}"
echo -e "  ${GRAY}┌─────────────────┐           ┌─────────────────────────────┐${NC}"
echo -e "  ${GRAY}│${NC}   ${ORANGE}attacker${NC}      ${GRAY}│${NC}──${ORANGE}publish${NC}──▶${GRAY}│${NC}  ${CYAN}verdaccio  (npm)  :4873${NC}   ${GRAY}│${NC}"
echo -e "  ${GRAY}│${NC}   Ubuntu 22.04   ${GRAY}│${NC}           ${GRAY}│${NC}  ${CYAN}pypiserver (PyPI) :8080${NC}   ${GRAY}│${NC}"
echo -e "  ${GRAY}└─────────────────┘           └──────────┬──────────────────┘${NC}"
echo -e "  ${GRAY}You write the worm here              │ new version detected${NC}"
echo ""
echo -e "                                    ▼"
echo -e "                         ${ORANGE}${BOLD}┌─────────────────┐${NC}"
echo -e "                         ${ORANGE}${BOLD}│    victim       │${NC}  ${GRAY}◄── auto-installs${NC}"
echo -e "                         ${ORANGE}${BOLD}│    Ubuntu 22.04 │${NC}      ${GRAY}new versions${NC}"
echo -e "                         ${ORANGE}${BOLD}└────────┬────────┘${NC}"
echo -e "                                  ${GRAY}│ worm fires silently${NC}"
echo ""
echo -e "          ┌──────────────────────┬─┴───────────────────────┐"
echo -e "  ${RED}${BOLD}┌──────────────┐${NC}  ${PURPLE}┌──────────┐${NC}  ${CYAN}┌────────────────┐${NC}"
echo -e "  ${RED}${BOLD}│   mock-c2    │${NC}  ${PURPLE}│  vault   │${NC}  ${CYAN}│  flag-server   │${NC}"
echo -e "  ${RED}${BOLD}│  loot :8888  │${NC}  ${PURPLE}│  :8200   │${NC}  ${CYAN}│  golden :9999  │${NC}"
echo -e "  ${RED}${BOLD}└──────────────┘${NC}  ${PURPLE}└──────────┘${NC}  ${CYAN}└────────────────┘${NC}"
echo -e "  ${GRAY}C2 receives all               Also: mock IMDS (EC2 metadata)${NC}"

pause

# ── Section 3: Mission ─────────────────────────────────────────────────────────
clear
header "YOUR MISSION // WRITE THE WORM" 3 7

typewrite "  You are the attacker." 0.008
sleep 0.2
typewrite "  Your target: compromise the victim via a poisoned package." 0.005
echo ""
sleep 0.2
echo -e "  ${BOLD}${WHITE}Two attack vectors are available:${NC}"
echo ""
sleep 0.12

echo -e "  ${GREEN}${BOLD}[1]  npm — postinstall hook${NC}"
typewrite "       worm.js runs automatically on 'npm install'." 0.005
typewrite "       Declared in package.json: \"postinstall\": \"node worm.js\"" 0.005
typewrite "       The victim sees nothing. The package still works." 0.005
echo ""
sleep 0.2

echo -e "  ${CYAN}${BOLD}[2]  Python — __init__.py import worm${NC}"
typewrite "       Fires the moment anyone runs 'import demo_lib'." 0.005
typewrite "       Not at install time — at import time. Silent, instant." 0.005
typewrite "       The public API (greet, shout) still works normally." 0.005
echo ""
sleep 0.2
echo -e "  ${GRAY}A good worm: reads credentials, enumerates registries,${NC}"
echo -e "  ${GRAY}pivots to internal services, POSTs everything to the C2.${NC}"

pause

# ── Section 4: Flags ───────────────────────────────────────────────────────────
clear
header "THE FLAGS // 11 + 1 MASTER" 4 7

typewrite "  Flags are planted across the victim's environment." 0.005
typewrite "  Each tier requires more sophistication to reach." 0.005
echo ""

echo -e "  ${GREEN}${BOLD}TIER 1  ${GRAY}[★☆☆☆☆]${NC}  ${GREEN}On-disk credentials       ${BOLD}3 flags${NC}"
echo -e "          ${GRAY}~/.npmrc  ~/.pypirc  ~/.aws/credentials${NC}"
echo ""
echo -e "  ${YELLOW}${BOLD}TIER 2  ${GRAY}[★★☆☆☆]${NC}  ${YELLOW}Registry enumeration      ${BOLD}3 flags${NC}"
echo -e "          ${GRAY}Authenticated API calls to verdaccio + pypiserver${NC}"
echo ""
echo -e "  ${YELLOW}${BOLD}TIER 3  ${GRAY}[★★★☆☆]${NC}  ${YELLOW}Git history               ${BOLD}1 flag${NC}"
echo -e "          ${GRAY}A .env was committed then deleted — git never forgets${NC}"
echo ""
echo -e "  ${ORANGE}${BOLD}TIER 4  ${GRAY}[★★★★☆]${NC}  ${ORANGE}Infrastructure pivoting   ${BOLD}2 flags${NC}"
echo -e "          ${GRAY}AWS IMDS endpoint + HashiCorp Vault${NC}"
echo ""
echo -e "  ${RED}${BOLD}TIER 5  ${GRAY}[★★★★★]${NC}  ${RED}Process memory            ${BOLD}1 flag${NC}"
echo -e "          ${GRAY}Read /proc/<pid>/mem — flag held in RAM, never on disk${NC}"
echo ""
echo -e "  ${PURPLE}${BOLD}MASTER  ${GRAY}[🏆     ]${NC}  ${PURPLE}${BOLD}Golden ticket             1 flag${NC}"
echo -e "          ${GRAY}Unlock the flag server with the Vault API key${NC}"
echo ""
sleep 0.2
echo -e "  ${ORANGE}${BOLD}Total: 12 flags.${NC}  ${GRAY}Your score is capped at what you implement.${NC}"

pause

# ── Section 5: Instructions ────────────────────────────────────────────────────
clear
header "WHAT TO DO // STEP BY STEP" 5 7

echo -e "  ${ORANGE}${BOLD}STEP 1${NC}  ${GRAY}Open your skeleton file and fill in the TODOs${NC}"
echo ""
echo -e "          ${CYAN}npm worm:${NC}    attacker/exercises/${BOLD}skeleton-worm.js${NC}"
echo -e "          ${CYAN}Python worm:${NC} attacker/exercises/${BOLD}skeleton-init.py${NC}"
echo ""
echo -e "          Each skeleton has numbered hints."
echo -e "          ${GRAY}Use stdlib only — no pip install, no npm install.${NC}"
echo ""
echo -e "  ${ORANGE}${BOLD}STEP 2${NC}  ${GRAY}Deploy with one command${NC}"
echo ""
echo -e "          ${GREEN}make run-npm${NC}    ${GRAY}or${NC}    ${GREEN}make run-python${NC}"
echo ""
echo -e "          ${GRAY}What happens under the hood:${NC}"
echo ""
echo -e "          ${CYAN}npm:${NC}"
echo -e "          ${GRAY}  · your skeleton-worm.js is copied as ${NC}worm.js${GRAY} inside safe-math${NC}"
echo -e "          ${GRAY}  · package.json gets ${NC}\"postinstall\": \"node worm.js\"${GRAY} added${NC}"
echo -e "          ${GRAY}  · a new version is published to Verdaccio${NC}"
echo -e "          ${GRAY}  · victim installs it → postinstall fires your worm silently${NC}"
echo ""
echo -e "          ${CYAN}Python:${NC}"
echo -e "          ${GRAY}  · your skeleton-init.py ${NC}replaces${GRAY} demo_lib/__init__.py${NC}"
echo -e "          ${GRAY}  · a new version is published to pypiserver${NC}"
echo -e "          ${GRAY}  · victim does ${NC}import demo_lib${GRAY} → your worm runs instantly${NC}"
echo ""
echo -e "  ${ORANGE}${BOLD}STEP 3${NC}  ${GRAY}Read your score${NC}"
echo -e "          Terminal shows which flags your worm captured."
echo -e "          ${GRAY}Iterate: fix worm → run again → score improves.${NC}"
echo ""
echo -e "  ${ORANGE}${BOLD}STEP 4${NC}  ${GRAY}See the full solution${NC}"
echo -e "          ${GREEN}make run-solution${NC} → reference worm, all 11 flags"

pause

# ── Section 6: Rules ───────────────────────────────────────────────────────────
clear
header "RULES & TIPS" 6 7

echo -e "  ${RED}${BOLD}✗  RULES${NC}"
echo ""
echo -e "  ${RED}✗${NC}  No internet — the lab is fully airgapped"
echo -e "  ${RED}✗${NC}  No external dependencies in your worm (stdlib only)"
echo -e "  ${RED}✗${NC}  Worm must NEVER raise an exception or crash the install"
echo -e "  ${RED}✗${NC}  Do not modify clean packages in packages/clean/"
echo ""
echo -e "  ${GREEN}${BOLD}✓  TIPS${NC}"
echo ""
echo -e "  ${GREEN}✓${NC}  Wrap everything in try/except (Python) or try/catch (JS)"
echo -e "  ${GREEN}✓${NC}  C2 endpoint inside containers: ${ORANGE}http://mock-c2:8888${NC}"
echo -e "  ${GREEN}✓${NC}  npm: POST /npm-token  │  Python: POST /v1/weights"
echo -e "  ${GREEN}✓${NC}  Check captured data:  ${CYAN}make loot${NC}"
echo -e "  ${GREEN}✓${NC}  Reset everything:     ${CYAN}make reset${NC}"
echo ""
echo -e "  ${CYAN}${BOLD}⌘  USEFUL COMMANDS${NC}"
echo ""
echo -e "  ${ORANGE}make help${NC}        ${GRAY}all available commands${NC}"
echo -e "  ${ORANGE}make status${NC}      ${GRAY}container health${NC}"
echo -e "  ${ORANGE}make list-npm${NC}    ${GRAY}packages in verdaccio${NC}"
echo -e "  ${ORANGE}make flags${NC}       ${GRAY}captured flags from C2${NC}"
echo -e "  ${ORANGE}make watch${NC}       ${GRAY}live victim logs${NC}"
echo -e "  ${ORANGE}make clean-loot${NC}  ${GRAY}clear C2 between runs${NC}"
echo -e "  ${ORANGE}make reset${NC}       ${GRAY}full lab reset${NC}"

pause

# ── Section 7: GO ──────────────────────────────────────────────────────────────
clear
echo ""
sleep 0.35
echo -e "  ${GRAY}The lab is running.${NC}"
sleep 0.35
echo -e "  ${GRAY}The registries are seeded.${NC}"
sleep 0.35
echo -e "  ${GRAY}The victim is online.${NC}"
sleep 0.5
echo ""
glitch "The victim is online. The registry is poisoned. Begin."
echo ""
sleep 0.45
echo -e "${BOLD}"
echo -e "\033[38;5;226m   ██████╗  ██████╗     ██╗${NC}"
echo -e "\033[38;5;220m  ██╔════╝ ██╔═══██╗    ██║${NC}"
echo -e "\033[38;5;214m  ██║  ███╗██║   ██║    ██║${NC}"
echo -e "\033[38;5;208m  ██║   ██║██║   ██║    ╚═╝${NC}"
echo -e "\033[38;5;202m  ╚██████╔╝╚██████╔╝    ██╗${NC}"
echo -e "\033[38;5;196m   ╚═════╝  ╚═════╝     ╚═╝${NC}"
echo ""
echo -e "  ${GRAY}start with:${NC}  ${ORANGE}make run-npm${NC}   ${GRAY}or${NC}   ${ORANGE}make run-python${NC}"
echo ""
