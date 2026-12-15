# Enterprise VLAN Segmentation & Guest Isolation Architecture

![Secret Scan](https://github.com/Waruingi-Sid/VLAN-Segmentation-Guest-Isolation/actions/workflows/secret-scan.yml/badge.svg)

A production multi-VLAN network segmentation, 802.1Q trunking, and zero-trust firewall policy blueprint designed for multi-office enterprise and hospitality environments using **Sophos Firewall**, **TP-Link Omada SDN**, and **D-Link Layer 2 switching**.

## Problem Statement
Flat, single-subnet networks expose critical infrastructure—Windows Servers, PBX systems, NVRs, and shared HP/Epson printers—to lateral movement from BYOD endpoints and guest Wi-Fi clients. This repository documents a zero-outage migration from a flat untagged LAN to six isolated VLANs with strict inter-VLAN access controls.

## Physical & Logical Topology
- **Edge Security & Inter-VLAN Router / DHCP:** Sophos Firewall (Sub-interfaces `Port1.10`–`Port1.99`)
- **Core Switch & SDN Controller:** TP-Link Omada Managed Switch + Omada Controller
- **Edge Distribution (Office 1):** D-Link Layer 2 Managed Switch (uplinked via 802.1Q trunk)
- **Wireless Access Layer (Offices 1–4):** 4x TP-Link Omada EAP Access Points broadcasting multi-SSID VLAN-mapped WLANs

## Repository Structure
```text
├── configs/
│   ├── sophos/          # Sub-interface, DHCP scope & zone definitions
│   ├── omada/           # Switch port profiles, 802.1Q trunks & SSID-to-VLAN mappings
│   └── dlink/           # Office 1 Layer 2 switch tagged/untagged port matrix
├── docs/
│   ├── adr/             # Architecture Decision Records (0001–0004)
│   ├── vlan-architecture.md
│   └── firewall-acl-matrix.md
├── runbooks/
│   └── flat-to-vlan-cutover.md
└── scripts/
    └── verify-isolation.sh
```

## Quick Links
- [IP & VLAN Architecture Plan](docs/vlan-architecture.md)
- [Inter-VLAN Firewall ACL Matrix](docs/firewall-acl-matrix.md)
- [Zero-Lockout Migration & Rollback Runbook](runbooks/flat-to-vlan-cutover.md)
