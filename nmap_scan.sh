#!/usr/bin/env bash
# nmap_scan.sh
# Simple helper script to run common Nmap scans against your Azure lab.

if [ -z "$1" ]; then
  echo "Usage: $0 <target-ip>"
  exit 1
fi

TARGET="$1"

echo "[+] Running basic TCP connect scan on $TARGET"
nmap -sT -Pn "$TARGET"

echo ""
echo "[+] Running version detection on common ports"
nmap -sV -Pn -p 22,80,443 "$TARGET"

echo ""
echo "[+] Running basic firewall/NSG rule check with verbose output"
nmap -sT -Pn -vv "$TARGET"
