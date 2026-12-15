# TP-Link Omada SDN: Switch Port Profiles & WLAN VLAN Mapping

## 1. Omada Controller VLAN Interfaces (`Settings -> Wired Networks -> LAN`)
Define VLANs `10`, `20`, `30`, `40`, `50`, and `99` as **VLAN-only** networks (since Sophos Firewall handles Layer 3 routing and DHCP).

## 2. Switch Port Profiles (`Settings -> Wired Networks -> LAN -> Switch Profiles`)

| Profile Name | Native Network (Untagged) | Tagged Networks | PVID | PoE | Target Ports |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `TRUNK-FIREWALL` | `MGMT (10)` | `20, 30, 40, 50, 99` | `10` | Off | Port 1 (Uplink to Sophos `Port1`) |
| `TRUNK-DLINK-OFC1` | `MGMT (10)` | `20, 30, 40, 99` | `10` | Off | Port 2 (Downlink to Office 1 D-Link Switch) |
| `TRUNK-OMADA-AP` | `MGMT (10)` | `30, 99` | `10` | On | Ports 3–5 (Omada EAPs in Offices 2, 3, 4) |
| `ACCESS-SERVERS-20` | `SERVERS-PRINT (20)` | None | `20` | Off | Ports 6–10 (Windows Servers, Proxmox Host, Printers) |
| `ACCESS-STAFF-30` | `CORP-STAFF (30)` | None | `30` | Off | Ports 11–16 (Core Rack / Admin Workstations) |
| `ACCESS-VOICE-40` | `VOICE-VOIP (40)` | None | `40` | On | Ports 17–20 (PBX Gateway & IP Phones) |
| `ACCESS-IOT-50` | `IOT-CCTV (50)` | None | `50` | On | Ports 21–24 (NVR & PoE CCTV Cameras) |

## 3. Wireless Network Profiles (`Settings -> Wireless Networks -> WLAN`)
- **`Corp-WiFi`:** VLAN ID `30` | WPA2/WPA3-PSK | Guest Network: **Off** | Fast Roaming (802.11r): **On**
- **`Ops-Handhelds`:** VLAN ID `30` | WPA2-PSK | Broadcast SSID: **Off** | Client Isolation: **Off**
- **`Guest-WiFi`:** VLAN ID `99` | WPA2-PSK or Captive Portal | **Guest Network: On** (enforces L2 wireless client isolation at the AP radio level) | Rate Limit: `10 Mbps Down / 5 Mbps Up` per client
