# IP Addressing, VLAN Allocation & Physical Topology

## 1. VLAN & Subnet Design
All Layer 3 routing and DHCP services are centralized on the **Sophos Firewall** via 802.1Q sub-interfaces on the LAN trunk interface (`Port1`). Native/untagged traffic on trunk links is pinned to **VLAN 10 (`MGMT`)** so Omada APs and switches maintain controller reachability during provisioning.

| VLAN ID | Name | Network / CIDR | Sophos Gateway | DHCP Pool | Security Zone | Purpose |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **10** | `MGMT` | `10.10.10.0/24` | `10.10.10.1` | `10.10.10.100–150` | `MGMT_ZONE` | Firewall, Omada Controller, Omada Switch, D-Link Switch, 4x EAPs |
| **20** | `SERVERS-PRINT` | `10.10.20.0/24` | `10.10.20.1` | `10.10.20.100–150` | `SERVER_ZONE` | Windows Servers, Monitoring LXCs, HP & Epson Network Printers |
| **30** | `CORP-STAFF` | `10.10.30.0/24` | `10.10.30.1` | `10.10.30.50–220` | `LAN_ZONE` | Staff PCs, MacBooks, PDAs (`Corp-WiFi` SSID) |
| **40** | `VOICE-VOIP` | `10.10.40.0/24` | `10.10.40.1` | `10.10.40.50–200` | `VOICE_ZONE` | IP Phones, PBX & VoIP Gateways |
| **50** | `IOT-CCTV` | `10.10.50.0/24` | `10.10.50.1` | `10.10.50.50–150` | `IOT_ZONE` | NVRs, IP Cameras, Facility Sensors |
| **99** | `GUEST-WIFI` | `10.10.99.0/24` | `10.10.99.1` | `10.10.99.20–250` | `GUEST_ZONE` | Visitor Wi-Fi (`Guest-WiFi` SSID — Internet-only, L2/L3 isolated) |

## 2. Office-by-Office Hardware Distribution
- **Core Rack:** Sophos Firewall `Port1` -> 802.1Q Trunk -> **TP-Link Omada Core Switch** (`Port 1`).
- **Office 1:** Omada Core Switch -> 802.1Q Trunk -> **D-Link L2 Switch** serving:
  - Office 1 Omada AP (`Trunk: Native VLAN 10, Tagged 30, 99`)
  - Staff Workstations (`Access: Untagged VLAN 30`)
  - HP & Epson Network Printers (`Access: Untagged VLAN 20` with DHCP static reservations)
- **Offices 2, 3 & 4:** Direct runs from Omada Core Switch -> **Omada EAP Access Points** (`Trunk: Native VLAN 10, Tagged 30, 99`).

## 3. Wireless SSID-to-VLAN Mapping (Omada Controller)

| SSID | VLAN ID | Security | Client Isolation | Band Steering |
| :--- | :--- | :--- | :--- | :--- |
| `Corp-WiFi` | `30` (`CORP-STAFF`) | WPA2/WPA3-Enterprise or PSK | Disabled (allows staff printer/file access via ACL) | Enabled |
| `Ops-Handhelds` | `30` (`CORP-STAFF`) | WPA2-PSK (Hidden/MAC-filtered) | Disabled | Enabled |
| `Guest-WiFi` | `99` (`GUEST-WIFI`) | Open / Captive Portal or WPA2-PSK | **Enabled** (blocks peer-to-peer wireless traffic) | Enabled |
