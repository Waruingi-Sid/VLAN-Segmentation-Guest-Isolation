# Sophos Firewall: Zone-to-Zone & Inter-VLAN ACL Policy Matrix

## 1. Security Principle: Default-Deny & Top-Down Precedence
Sophos Firewall evaluates rules **top-to-bottom** and enforces an implicit **Default Drop** at the bottom of the rulebase. Explicit `DROP` rules for untrusted zones (`GUEST_ZONE` and `IOT_ZONE`) are placed at the very top of the policy table so they are evaluated before any `WAN` (Internet) outbound rules.

## 2. Master Firewall Rule Table (Ordered Top-to-Bottom)

| Priority | Rule Name | Source Zone / Net | Destination Zone / Net | Service / Ports | Action | Logging | Rationale |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **1** | `BLOCK_GUEST_TO_INTERNAL` | `GUEST_ZONE` (`10.10.99.0/24`) | `ANY_RFC1918_INTERNAL` (`10.0.0.0/8`, `172.16.0.0/12`, `192.168.0.0/16`) | `ANY` | **DROP** | **Enabled** | Prevents Guest Wi-Fi clients from reaching printers, servers, APs, or staff PCs |
| **2** | `ALLOW_GUEST_INTERNET` | `GUEST_ZONE` (`10.10.99.0/24`) | `WAN` | `HTTP, HTTPS, DNS (53), NTP (123)` | **ACCEPT** | Disabled | Permits restricted internet-only browsing for guests (blocks outbound SMTP/torrent ports) |
| **3** | `BLOCK_IOT_TO_INTERNAL` | `IOT_ZONE` (`10.10.50.0/24`) | `MGMT_ZONE`, `SERVER_ZONE`, `LAN_ZONE`, `VOICE_ZONE` | `ANY` | **DROP** | **Enabled** | Isolates NVRs and cameras from initiating connections into corporate networks |
| **4** | `ALLOW_STAFF_PRINTING` | `LAN_ZONE` (`10.10.30.0/24`) | `SERVER_ZONE` (`HP_Epson_Printers` host group) | `TCP 9100 (RAW), 631 (IPP), 515 (LPD), ICMP` | **ACCEPT** | Disabled | Allows staff laptops/PCs to print across VLANs without exposing server admin ports |
| **5** | `ALLOW_STAFF_AD_FILES` | `LAN_ZONE` (`10.10.30.0/24`) | `SERVER_ZONE` (`Windows_Domain_Servers`) | `DNS (53), Kerberos (88), LDAP (389/636), SMB (445)` | **ACCEPT** | Disabled | Permits Active Directory authentication and authorized file shares only |
| **6** | `ALLOW_MGMT_ADMIN` | `MGMT_ZONE` (`Admin_Jump_Hosts`) | `MGMT_ZONE`, `SERVER_ZONE`, `IOT_ZONE` | `SSH (22), HTTPS (443/8443), SNMP (161), ICMP` | **ACCEPT** | **Enabled** | Allows IT administrators to manage switches, APs, servers, and NVRs |
| **7** | `ALLOW_CORP_INTERNET` | `LAN_ZONE`, `SERVER_ZONE`, `VOICE_ZONE` | `WAN` | `ANY` (Web/IPS filtered) | **ACCEPT** | Disabled | Standard outbound internet access with Sophos IPS and web filtering applied |
| **99** | `IMPLICIT_DEFAULT_DROP` | `ANY` | `ANY` | `ANY` | **DROP** | **Enabled** | Blocks all unapproved inter-VLAN lateral traffic |

## 3. Defense-in-Depth Layering (Why Two Layers Block Guest-to-Printer Traffic)
1. **Layer 2 (Omada EAP Radio Isolation):** `Guest-WiFi` has **Guest Network / Client Isolation** enabled, preventing two guests on the same AP from scanning or ARP-spoofing each other.
2. **Layer 3 (Sophos Firewall Rule #1):** Any packet leaving `VLAN 99` destined for `10.10.20.0/24` (Printers/Servers) or `10.10.10.0/24` (Network Gear) is dropped at the gateway and logged for audit review.
