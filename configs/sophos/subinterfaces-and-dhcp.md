# Sophos Firewall: 802.1Q Sub-Interfaces, Zones & DHCP Scopes

## 1. Physical Trunk Interface (`Port1` — LAN Uplink to Omada Core Switch)
- **Physical Port (`Port1`):** Unassigned IPv4 address (acts solely as the 802.1Q parent trunk interface).
- **Native / Untagged Handling:** Untagged frames arriving on `Port1` are pinned to **VLAN 10 (`MGMT`)** on the Omada Core Switch so management traffic remains reachable during initial provisioning.

## 2. 802.1Q VLAN Sub-Interfaces (`Network -> Interfaces -> Add VLAN`)

| Sub-Interface | Parent | VLAN ID | Security Zone | IPv4 / Netmask | Device Access (Local Service ACL) |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `Port1.10` | `Port1` | `10` | `MGMT_ZONE` | `10.10.10.1/24` | HTTPS Admin, SSH, SNMP, Ping (Admin IPs only) |
| `Port1.20` | `Port1` | `20` | `SERVER_ZONE` | `10.10.20.1/24` | DNS, NTP, Ping |
| `Port1.30` | `Port1` | `30` | `LAN_ZONE` | `10.10.30.1/24` | DNS, NTP, Ping |
| `Port1.40` | `Port1` | `40` | `VOICE_ZONE` | `10.10.40.1/24` | NTP, Ping |
| `Port1.50` | `Port1` | `50` | `IOT_ZONE` | `10.10.50.1/24` | NTP only |
| `Port1.99` | `Port1` | `99` | `GUEST_ZONE` | `10.10.99.1/24` | DNS, DHCP only (HTTPS/SSH/Ping **disabled**) |

## 3. Centralized DHCP Server Scopes (`Network -> DHCP`)

| Scope Name | Interface | IP Range | Gateway | Primary DNS | Secondary DNS | Lease Time |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `DHCP_MGMT_10` | `Port1.10` | `10.10.10.100 – 10.10.10.150` | `10.10.10.1` | `10.10.10.1` | `1.1.1.1` | `1440 min` (24h) |
| `DHCP_SERVERS_20` | `Port1.20` | `10.10.20.100 – 10.10.20.150` | `10.10.20.1` | `10.10.20.10` (AD DNS) | `10.10.20.1` | `2880 min` (48h) |
| `DHCP_STAFF_30` | `Port1.30` | `10.10.30.50 – 10.10.30.220` | `10.10.30.1` | `10.10.20.10` (AD DNS) | `10.10.30.1` | `480 min` (8h) |
| `DHCP_VOICE_40` | `Port1.40` | `10.10.40.50 – 10.10.40.200` | `10.10.40.1` | `10.10.40.1` | `8.8.8.8` | `1440 min` (24h) |
| `DHCP_IOT_50` | `Port1.50` | `10.10.50.50 – 10.10.50.150` | `10.10.50.1` | `10.10.50.1` | `1.1.1.1` | `1440 min` (24h) |
| `DHCP_GUEST_99` | `Port1.99` | `10.10.99.20 – 10.10.99.250` | `10.10.99.1` | `1.1.1.1` | `8.8.8.8` | `120 min` (2h) |

### Static DHCP Reservations (Examples)
- `10.10.10.2` — TP-Link Omada Core Switch (`MGMT`)
- `10.10.10.3` — D-Link Office 1 L2 Switch (`MGMT`)
- `10.10.10.10` — Omada Software/Hardware Controller (`MGMT`)
- `10.10.10.11–14` — Omada EAPs (Offices 1–4)
- `10.10.20.10` — Primary Windows Server (AD / DNS / File)
- `10.10.20.20–25` — HP & Epson Network Printers (`SERVERS-PRINT`)
