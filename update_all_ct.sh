#/usr/bin/env bash

# Vérification des mises à jour de tous les CT Proxmox
# À exécuter sur l'hôte Proxmox en root

set -u

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

# Récupération de tous les CT
CTIDS=$(pct list | awk 'NR>1 {print $1}')

if [[ -z "$CTIDS" ]]; then
  echo "No CT found."
  exit 0
fi

for CTID in $CTIDS; do
  echo -e "${CYAN}[$CTID]${NC} Verifying status..."

  STATUS=$(pct status "$CTID" | awk '{print $2}')

  if [[ "$STATUS" != "running" ]]; then
    echo -e "\e[1A\e[K${YELLOW}[$CTID] SKIP${NC} - CT with status ${STATUS}"
    echo -e ""
    continue
  fi

  echo -e "\e[1A\e[K${CYAN}[$CTID]${NC} Verifying package manager..."

  if pct exec "$CTID" -- bash -c 'command -v nala >/dev/null 2>&1'; then
    echo -e "\e[1A\e[K${GREEN}[$CTID]${NC} Nala available. Full Upgrade"
    RESULT=$(pct exec "$CTID" -- bash -c "nala full-upgrade -y 2>/dev/null")
    echo -e "\e[1A\e[K${GREEN}[$CTID]${NC} Nala available. Autopurge"
    RESULT=$(pct exec "$CTID" -- bash -c "nala autopurge -y 2>/dev/null")
    echo -e "\e[1A\e[K${GREEN}[$CTID]${NC} Nala available. Purge"
    RESULT=$(pct exec "$CTID" -- bash -c "apt purge -y '~c' 2>/dev/null")
    echo -e "\e[1A\e[K${GREEN}[$CTID]${NC} Nala available. [${GREEN}DONE${NC}]"
  elif pct exec "$CTID" -- bash -c 'command -v apt-get >/dev/null 2>&1'; then
    echo -e "\e[1A\e[K${GREEN}[$CTID]${NC} Apt-get available. Full Upgrade"
    RESULT=$(pct exec "$CTID" -- bash -c "apt-get full-upgrade -y 2>/dev/null")
    echo -e "\e[1A\e[K${GREEN}[$CTID]${NC} Apt-get available. Autopurge"
    RESULT=$(pct exec "$CTID" -- bash -c "apt-get autopurge -y 2>/dev/null")
    echo -e "\e[1A\e[K${GREEN}[$CTID]${NC} Apt-get available. Purge"
    RESULT=$(pct exec "$CTID" -- bash -c "apt purge -y '~c' 2>/dev/null")
    echo -e "\e[1A\e[K${GREEN}[$CTID]${NC} Apt-get available. [${GREEN}DONE${NC}]"
  elif pct exec "$CTID" -- bash -c 'command -v apt >/dev/null 2>&1'; then
    echo -e "\e[1A\e[K${GREEN}[$CTID]${NC} Apt available. Full Upgrade"
    RESULT=$(pct exec "$CTID" -- bash -c "apt full-upgrade -y 2>/dev/null")
    echo -e "\e[1A\e[K${GREEN}[$CTID]${NC} Apt available. Autopurge"
    RESULT=$(pct exec "$CTID" -- bash -c "apt autopurge -y 2>/dev/null")
    echo -e "\e[1A\e[K${GREEN}[$CTID]${NC} Apt available. Purge"
    RESULT=$(pct exec "$CTID" -- bash -c "apt purge -y '~c' 2>/dev/null")
    echo -e "\e[1A\e[K${GREEN}[$CTID]${NC} Apt available. [${GREEN}DONE${NC}]"
  elif pct exec "$CTID" -- bash -c 'command -v dnf >/dev/null 2>&1'; then
    echo -e "\e[1A\e[K${GREEN}[$CTID]${NC} Dnf available. Upgrade"
    RESULT=$(pct exec "$CTID" -- bash -c "dnf upgrade -y 2>/dev/null")
    echo -e "\e[1A\e[K${GREEN}[$CTID]${NC} Dnf available. Autoremove"
    RESULT=$(pct exec "$CTID" -- bash -c "dnf autoremove -y 2>/dev/null")
    echo -e "\e[1A\e[K${GREEN}[$CTID]${NC} Dnf available. Clean All"
    RESULT=$(pct exec "$CTID" -- bash -c "dnf clean all -y 2>/dev/null")
    echo -e "\e[1A\e[K${GREEN}[$CTID]${NC} Dnf available. [${GREEN}DONE${NC}]"
  elif pct exec "$CTID" -- bash -c 'command -v apk >/dev/null 2>&1'; then
    echo -e "\e[1A\e[K${GREEN}[$CTID]${NC} Apk available. Update"
    RESULT=$(pct exec "$CTID" -- bash -c "apk update 2>/dev/null")
    echo -e "\e[1A\e[K${GREEN}[$CTID]${NC} Apk available. Upgrade"
    RESULT=$(pct exec "$CTID" -- bash -c "apk upgrade 2>/dev/null")
    echo -e "\e[1A\e[K${GREEN}[$CTID]${NC} Apk available. [${GREEN}DONE${NC}]"
  else
    echo -e "\e[1A\e[K${RED}[$CTID]${NC} Package manager unknown"
  fi

  if pct exec "$CTID" -- bash -c 'command -v update >/dev/null 2>&1'; then
    echo -e "${GREEN}[$CTID]${NC} 'update' command available. CT created with Community Scripts. Running."
    RESULT=$(pct exec "$CTID" -- bash -c 'PHS_SILENT=1 update')
    echo -e ""
  fi

  RESULT=""
  echo -e "$RESULT"
done
