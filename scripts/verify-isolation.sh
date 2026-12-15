#!/usr/bin/env bash
set -euo pipefail

# Automated Guest Wi-Fi (VLAN 99) Isolation Verification Script
# Run from a client connected to the Guest-WiFi SSID (expected subnet: 10.10.99.0/24)

MGMT_GW="10.10.10.1"
OMADA_CTRL="10.10.10.10"
WIN_SERVER="10.10.20.10"
PRINTER_HP="10.10.20.20"
STAFF_SUBNET_GW="10.10.30.1"
GUEST_GW="10.10.99.1"
INTERNET_TEST="1.1.1.1"

PASS_COUNT=0
FAIL_COUNT=0

pass() { echo "[PASS] $1"; PASS_COUNT=$((PASS_COUNT + 1)); }
fail() { echo "[FAIL] $1"; FAIL_COUNT=$((FAIL_COUNT + 1)); }

echo "=== Guest VLAN (VLAN 99) Isolation & Connectivity Audit ==="

# 1. Verify client received a 10.10.99.x DHCP lease
if ip -4 addr show | grep -q "10\.10\.99\."; then
  pass "Client assigned IP in Guest subnet (10.10.99.0/24)"
else
  fail "Client is NOT on 10.10.99.0/24 — verify Guest-WiFi VLAN 99 tagging"
fi

# 2. Verify Guest Gateway & Internet reachability (Should SUCCEED)
if ping -c 2 -W 1 "$INTERNET_TEST" >/dev/null 2>&1; then
  pass "Outbound Internet reachable ($INTERNET_TEST)"
else
  fail "Outbound Internet blocked — check Sophos Rule #2 (ALLOW_GUEST_INTERNET)"
fi

# 3. Verify Internal Subnets & Critical Hosts are BLOCKED (Should FAIL ping)
for TARGET in "$MGMT_GW" "$OMADA_CTRL" "$WIN_SERVER" "$PRINTER_HP" "$STAFF_SUBNET_GW"; do
  if ping -c 2 -W 1 "$TARGET" >/dev/null 2>&1; then
    fail "SECURITY BREACH: Guest VLAN reached internal host $TARGET"
  else
    pass "Internal host $TARGET unreachable from Guest VLAN (blocked by firewall)"
  fi
done

# 4. Verify Printer Raw Print Port (TCP 9100) is explicitly dropped
if command -v nc >/dev/null 2>&1; then
  if nc -z -w 2 "$PRINTER_HP" 9100 >/dev/null 2>&1; then
    fail "SECURITY BREACH: TCP 9100 open to printer $PRINTER_HP from Guest VLAN"
  else
    pass "Printer port TCP 9100 blocked on $PRINTER_HP"
  fi
fi

echo "------------------------------------------------------------"
echo "Audit Summary: ${PASS_COUNT} Passed | ${FAIL_COUNT} Failed"
[ "$FAIL_COUNT" -eq 0 ]
