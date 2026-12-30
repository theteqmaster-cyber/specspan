#!/usr/bin/env bash
# =============================================
#  dualwifi.sh — Dual WiFi Download Manager
#  USB adapter → downloads (MAC spoofed)
#  PCI adapter → normal traffic
# =============================================

USB_IF="wlxc8fe0fd07841"   # USB WiFi6
PCI_IF="wlp1s0"            # PCI (internal) WiFi
SSID="NUST-Student 1"      # USB adapter's SSID

# ── Colors ──────────────────────────────────
RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
CYAN='\033[0;36m'; BOLD='\033[1m'; NC='\033[0m'

banner() {
  echo -e "${CYAN}"
  echo "  ┌─────────────────────────────────────┐"
  echo "  │     🛜  Dual WiFi Manager  🛜        │"
  echo "  │  USB → Downloads  |  PCI → Normal   │"
  echo "  └─────────────────────────────────────┘"
  echo -e "${NC}"
}

status() {
  echo -e "\n${BOLD}── Interface Status ──────────────────────${NC}"
  USB_IP=$(ip addr show "$USB_IF" 2>/dev/null | grep 'inet ' | awk '{print $2}' | cut -d/ -f1)
  PCI_IP=$(ip addr show "$PCI_IF" 2>/dev/null | grep 'inet ' | awk '{print $2}' | cut -d/ -f1)
  USB_MAC=$(ip link show "$USB_IF" 2>/dev/null | grep 'link/ether' | awk '{print $2}')
  PCI_MAC=$(ip link show "$PCI_IF" 2>/dev/null | grep 'link/ether' | awk '{print $2}')

  echo -e "  ${GREEN}USB  ($USB_IF)${NC}"
  echo -e "    IP  : ${USB_IP:-not connected}"
  echo -e "    MAC : ${USB_MAC:-unknown}"
  echo -e "  ${YELLOW}PCI  ($PCI_IF)${NC}"
  echo -e "    IP  : ${PCI_IP:-not connected}"
  echo -e "    MAC : ${PCI_MAC:-unknown}"
  echo ""
}

setup_routing() {
  echo -e "${CYAN}[*] Setting up policy routing for USB adapter...${NC}"
  USB_IP=$(ip addr show "$USB_IF" | grep 'inet ' | awk '{print $2}' | cut -d/ -f1)
  USB_GW=$(ip route show dev "$USB_IF" | grep default | awk '{print $3}')

  if [[ -z "$USB_IP" || -z "$USB_GW" ]]; then
    echo -e "${RED}[!] USB adapter has no IP/gateway. Is it connected?${NC}"
    return 1
  fi

  # Flush old rules for table 200
  sudo ip route flush table 200 2>/dev/null

  sudo ip route add default via "$USB_GW" dev "$USB_IF" table 200
  sudo ip rule del from "$USB_IP" 2>/dev/null
  sudo ip rule add from "$USB_IP" table 200

  echo -e "${GREEN}[✓] Routing ready — USB IP: $USB_IP, GW: $USB_GW${NC}"
}

spoof_mac() {
  echo -e "${CYAN}[*] Spoofing MAC on $USB_IF...${NC}"
  OLD_MAC=$(ip link show "$USB_IF" | grep 'link/ether' | awk '{print $2}')
  sudo nmcli device disconnect "$USB_IF" 2>/dev/null
  sleep 1
  sudo ip link set "$USB_IF" down
  sudo macchanger -r "$USB_IF"
  sudo ip link set "$USB_IF" up
  sleep 1
  sudo nmcli device connect "$USB_IF" 2>/dev/null
  sleep 3
  NEW_MAC=$(ip link show "$USB_IF" | grep 'link/ether' | awk '{print $2}')
  echo -e "${GREEN}[✓] MAC changed: $OLD_MAC → $NEW_MAC${NC}"
  echo -e "${YELLOW}[*] Waiting for reconnect...${NC}"
  # Wait for IP
  for i in {1..15}; do
    IP=$(ip addr show "$USB_IF" | grep 'inet ' | awk '{print $2}' | cut -d/ -f1)
    [[ -n "$IP" ]] && echo -e "${GREEN}[✓] Reconnected! IP: $IP${NC}" && return
    sleep 1; echo -n "."
  done
  echo -e "\n${RED}[!] Reconnect timed out. Try 'nmcli device connect $USB_IF' manually.${NC}"
}

launch_browser() {
  echo -e "${CYAN}[*] Launching Firefox on USB adapter via network namespace...${NC}"
  USB_IP=$(ip addr show "$USB_IF" | grep 'inet ' | awk '{print $2}')          # e.g. 10.120.2.39/16
  USB_BARE=$(echo "$USB_IP" | cut -d/ -f1)
  USB_PREFIX=$(echo "$USB_IP" | cut -d/ -f2)
  USB_GW=$(ip route show dev "$USB_IF" | grep default | awk '{print $3}')

  if [[ -z "$USB_BARE" || -z "$USB_GW" ]]; then
    echo -e "${RED}[!] USB adapter not connected. Is it up?${NC}"
    return
  fi

  NS="ff-usb-ns"
  MV="ff-macvlan"

  # Clean up any previous run
  sudo ip netns del "$NS" 2>/dev/null
  sudo ip link del "$MV" 2>/dev/null

  # Create macvlan on USB adapter (gets own MAC, separate from host)
  sudo ip link add "$MV" link "$USB_IF" type macvlan mode bridge
  # Put it in a new network namespace
  sudo ip netns add "$NS"
  sudo ip link set "$MV" netns "$NS"
  # Bring it up with the same subnet as USB, but get fresh IP via DHCP
  sudo ip netns exec "$NS" ip link set lo up
  sudo ip netns exec "$NS" ip link set "$MV" up
  sudo ip netns exec "$NS" dhclient "$MV" -q &
  echo -e "${YELLOW}[*] Getting IP via DHCP for isolated interface...${NC}"
  sleep 4  # wait for DHCP lease
  # Set gateway
  sudo ip netns exec "$NS" ip route add default via "$USB_GW" 2>/dev/null

  NS_IP=$(sudo ip netns exec "$NS" ip addr show "$MV" | grep 'inet ' | awk '{print $2}' | cut -d/ -f1)
  echo -e "${GREEN}[✓] Namespace IP: ${NS_IP:-waiting for DHCP...}${NC}"

  mkdir -p /tmp/ff-usb-profile
  echo -e "${CYAN}[*] Launching Firefox in USB namespace...${NC}"
  # Run Firefox inside the namespace as current user
  sudo ip netns exec "$NS" sudo -u "$USER" \
    env DISPLAY="$DISPLAY" XAUTHORITY="$XAUTHORITY" \
    firefox --no-remote --profile /tmp/ff-usb-profile &

  echo -e "${GREEN}[✓] Firefox running through USB adapter (isolated). Downloads bypass PCI.${NC}"
  echo -e "${YELLOW}    To clean up namespace after closing Firefox, run:${NC}"
  echo -e "    sudo ip netns del $NS && sudo ip link del $MV 2>/dev/null"
}

download_with_aria2() {
  USB_IP=$(ip addr show "$USB_IF" | grep 'inet ' | awk '{print $2}' | cut -d/ -f1)
  if [[ -z "$USB_IP" ]]; then
    echo -e "${RED}[!] USB adapter not connected.${NC}"; return
  fi

  echo -e "${BOLD}Enter download URL:${NC}"
  read -r URL
  echo -e "${BOLD}Save to directory [default: ~/Downloads]:${NC}"
  read -r DEST
  DEST="${DEST:-$HOME/Downloads}"
  mkdir -p "$DEST"

  if command -v aria2c &>/dev/null; then
    echo -e "${CYAN}[*] Downloading via aria2c on USB adapter...${NC}"
    aria2c \
      --interface="$USB_IF" \
      --dir="$DEST" \
      --split=16 \
      --max-connection-per-server=16 \
      --min-split-size=1M \
      --file-allocation=none \
      "$URL"
  else
    echo -e "${YELLOW}[!] aria2c not found. Using wget instead...${NC}"
    wget --bind-address="$USB_IP" -P "$DEST" "$URL"
  fi
}

install_aria2() {
  echo -e "${CYAN}[*] Installing aria2...${NC}"
  sudo apt install -y aria2
  echo -e "${GREEN}[✓] aria2 installed.${NC}"
}

# ── Main Menu ───────────────────────────────
banner
status

echo -e "${BOLD}What do you want to do?${NC}"
echo "  [1] Spoof USB MAC + Reconnect     (reset throttle)"
echo "  [2] Setup Policy Routing          (route apps via USB)"
echo "  [3] Launch Firefox on USB WiFi    (browser downloads)"
echo "  [4] Download file via USB (aria2) (fast CLI download)"
echo "  [5] Install aria2                 (if not installed)"
echo "  [6] Show interface status"
echo "  [q] Quit"
echo ""
echo -n "Choice: "
read -r CHOICE

case "$CHOICE" in
  1) spoof_mac ;;
  2) setup_routing ;;
  3) launch_browser ;;
  4) download_with_aria2 ;;
  5) install_aria2 ;;
  6) status ;;
  q|Q) echo "Bye!"; exit 0 ;;
  *) echo -e "${RED}Invalid choice.${NC}" ;;
esac
