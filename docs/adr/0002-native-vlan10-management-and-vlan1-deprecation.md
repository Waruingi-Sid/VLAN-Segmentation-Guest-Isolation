# ADR 0002: Pin Trunk Native VLAN to VLAN 10 (MGMT) and Deprecate VLAN 1

- **Status:** Accepted
- **Date:** 2026-12-15

## Context
By default, TP-Link Omada and D-Link switches place all ports in untagged `VLAN 1` and expect management traffic untagged during initial adoption. Leaving production devices on `VLAN 1` creates double-tagging / VLAN-hopping exposure and blurs management boundaries.

## Decision
Assign **VLAN 10 (`MGMT`)** as the untagged Native VLAN (PVID `10`) on all switch-to-switch and switch-to-AP trunks, migrate all switch/AP management IPs into `10.10.10.0/24`, and strip `VLAN 1` membership from all active ports post-cutover.

## Consequences
- **Positive:** Omada EAPs and switches receive untagged `VLAN 10` DHCP leases out of the box without losing controller adoption during migration, while `VLAN 1` is completely eliminated from active ports.
- **Negative:** Requires discipline to ensure every new trunk port explicitly sets `PVID = 10` before connecting downstream hardware.
