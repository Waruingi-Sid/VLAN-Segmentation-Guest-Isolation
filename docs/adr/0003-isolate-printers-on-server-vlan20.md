# ADR 0003: Place Network Printers on VLAN 20 with Explicit Print-Port ACLs

- **Status:** Accepted
- **Date:** 2026-12-15

## Context
HP and Epson network printers in Office 1 must be reachable by staff workstations (`VLAN 30`) and Windows print/file servers (`VLAN 20`), but must be completely unreachable from `Guest-WiFi` (`VLAN 99`) and `IOT-CCTV` (`VLAN 50`).

## Decision
Place all network printers in **VLAN 20 (`SERVERS-PRINT`)** with static DHCP reservations (`10.10.20.20–25`), block `GUEST_ZONE` from all RFC1918 subnets at the top of the Sophos rulebase, and permit `LAN_ZONE` (`VLAN 30`) access strictly to print ports (`TCP 9100, 631, 515`).

## Consequences
- **Positive:** Zero printer exposure to guest devices, clean separation between static infrastructure and dynamic user endpoints, and reduced broadcast noise on `VLAN 30`.
- **Negative:** Requires opening explicit print ports (`9100`, `631`, `515`) in Sophos Firewall Rule #4 so cross-subnet printing works seamlessly without relying on Layer 2 mDNS broadcasts.
