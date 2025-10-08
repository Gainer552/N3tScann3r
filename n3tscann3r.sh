#!/usr/bin/env bash
# net-min.sh — concise network snapshot (read-only)
# Usage: ./net-min.sh [--no-color]
set -Eeuo pipefail; IFS=$'\n\t'

NC=0; [[ "${1:-}" == "--no-color" ]] && NC=1
c(){ [[ $NC -eq 1 ]] && printf "%s" "" || printf "\e[%sm" "$1"; }
B=$(c 1); R=$(c 31); G=$(c 32); Y=$(c 33); C=$(c 36); U=$(c 4); Z=$(c 0)

have(){ command -v "$1" >/dev/null 2>&1; }
hdr(){ printf "\n%s== %s ==%s\n" "$B$C" "$1" "$Z"; }
note(){ printf "%s%s%s\n" "$Y" "$*" "$Z"; }

safe(){ "$@" 2>/dev/null || true; }
first(){ head -n "${1:-50}"; }

hdr "System"
printf "%sHost:%s %s | %sUptime:%s %s | %sTZ:%s %s\n" "$G" "$Z" "$(hostname -f 2>/dev/null || hostname)" "$G" "$Z" "$(uptime -p 2>/dev/null || true)" "$G" "$Z" "$(timedatectl 2>/dev/null|awk -F': ' '/Time zone/ {print $2}'||date +%Z)"

hdr "Interfaces & Addresses"
if have ip; then
  safe ip -brief link | sed 's/^/link: /'
  echo
  safe ip -brief addr | sed 's/^/addr: /'
  echo
  safe ip -s link | awk 'NR==1||/state/||/RX:|TX:/{print}' | sed 's/^/stat: /'
elif have ifconfig; then
  safe ifconfig -a
else
  note "Missing ip/ifconfig"
fi

hdr "Link speed (ethtool)"
if have ethtool && have ip; then
  for i in $(ip -o link show | awk -F': ' '{print $2}' | cut -d@ -f1 | grep -v '^lo$'); do
    printf "%s: " "$i"; safe ethtool "$i" | awk -F': ' '/Speed:|Link detected:/{printf "%s ",$2}'; echo
  done
else note "Install ethtool for speed/link"; fi

hdr "Routing"
if have ip; then
  printf "%sDefault GW:%s %s\n" "$G" "$Z" "$(ip route get 1.1.1.1 2>/dev/null|awk '/via/{print $3;exit}'||echo N/A)"
  safe ip route show | sed 's/^/rt: /'
else note "Missing ip for routes"; fi

hdr "DNS"
[[ -f /etc/resolv.conf ]] && { echo "/etc/resolv.conf:"; safe sed 's/^/  /' /etc/resolv.conf; } || note "No resolv.conf"
[[ -f /etc/hosts ]] && { echo "/etc/hosts (first 50 lines):"; safe sed 's/^/  /' /etc/hosts | first 50; }
if have dig; then echo -n "dig -x 8.8.8.8: "; safe dig +short -x 8.8.8.8 | tr '\n' ' '; echo
elif have nslookup; then echo "nslookup 8.8.8.8:"; safe nslookup 8.8.8.8 | first 10 | sed 's/^/  /'
fi

hdr "Sockets (listening) & Summary"
if have ss; then
  echo "ss -tunlp:"; safe ss -tunlp | sed 's/^/  /'
  echo; echo "ss -s:"; safe ss -s | sed 's/^/  /'
elif have netstat; then
  echo "netstat -tunlp:"; safe netstat -tunlp | sed 's/^/  /'
else note "Install ss/netstat to list sockets"; fi

hdr "Neighbors (ARP/ND)"
if have ip; then safe ip neigh show | sed 's/^/  /'
elif have arp; then safe arp -a | sed 's/^/  /'
else note "No ip neigh/arp"; fi

hdr "Wireless"
if have nmcli; then
  echo "nmcli device status:"; safe nmcli device status | sed 's/^/  /'
  echo "nmcli wifi (active/SSID/device):"; safe nmcli -f active,ssid,device dev wifi | sed 's/^/  /'
elif have iw; then safe iw dev | sed 's/^/  /'
else note "No nmcli/iw"; fi

hdr "Firewall"
if have nft; then echo "nftables ruleset (first 200):"; safe nft list ruleset | first 200 | sed 's/^/  /'
elif have iptables-save; then echo "iptables-save (first 200):"; safe iptables-save | first 200 | sed 's/^/  /'
elif have ufw; then echo "ufw status:"; safe ufw status | sed 's/^/  /'
else note "No nft/iptables/ufw detected"; fi

hdr "DHCP / Resolver services (best effort)"
if have systemctl; then
  safe systemctl --type=service --state=running | egrep -i 'network|dhcp|resolv|systemd-resolved|NetworkManager' | sed 's/^/  /' || true
fi

hdr "Packages / Versions (quick)"
for b in ip ss ethtool nft iptables nmcli iw openssl; do
  if have "$b"; then
    v="$({ "$b" --version || "$b" -V || "$b" -v; } 2>/dev/null | head -n1)"; printf "  %s: %s\n" "$b" "${v:-version unknown}"
  else
    printf "  %s: %sMISSING%s\n" "$b" "$Y" "$Z"
  fi
done

hdr "Checks"
if have ip && ip route show default >/dev/null 2>&1; then echo "  Default route: ${G}present${Z}"; else echo "  Default route: ${R}missing${Z}"; fi
if have ip && ip -o -4 addr show up scope global | grep -q .; then echo "  IPv4 addr: ${G}present${Z}"; else echo "  IPv4 addr: ${R}none${Z}"; fi
if [[ $EUID -ne 0 ]]; then echo "  ${Y}Not root: some details may be hidden (try sudo).${Z}"; fi
