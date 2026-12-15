# Office 1: D-Link Layer 2 Managed Switch 802.1Q Port Matrix

Because the D-Link switch sits at the edge in **Office 1** serving a mixed set of endpoints (an Omada AP, staff PCs, IP phones, and HP/Epson network printers), every port must explicitly enforce 802.1Q tagging and PVID assignment.

## 1. D-Link 802.1Q VLAN Table (`L2 Features -> VLAN -> 802.1Q VLAN`)

| Port(s) | Role / Connected Device | Link Mode | PVID (Untagged) | Tagged VLANs | Security & Loop Guard |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Port 1** | Uplink to Omada Core Switch (`Port 2`) | **Trunk** | `10` (`MGMT`) | `20, 30, 40, 99` | Storm Control + STP Edge Off |
| **Port 2** | Office 1 Omada EAP Access Point | **Trunk** | `10` (`MGMT`) | `30, 99` | Storm Control + STP Edge On |
| **Ports 3–4** | HP & Epson Network Printers | **Access** | `20` (`SERVERS-PRINT`) | None | Port Security (Sticky MAC) |
| **Ports 5–12** | Office 1 Staff Windows PCs / Docks | **Access** | `30` (`CORP-STAFF`) | None | BPDU Guard + Storm Control |
| **Ports 13–14** | Office 1 Desk IP Phones | **Access** | `40` (`VOICE-VOIP`) | None | QoS DSCP 46 Priority |
| **Ports 15–16** | Unused / Spare Ports | **Disabled** | `999` (`BLACKHOLE`) | None | Administratively Shutdown |

## 2. Key Layer 2 Hardening Steps on D-Link
1. **Remove all ports from Default `VLAN 1`:** Once `Port 1` trunking is verified on `VLAN 10`, strip `VLAN 1` membership from all active ports to eliminate VLAN-hopping vectors.
2. **Management IP Restriction:** Bind the D-Link web/SSH management interface exclusively to **VLAN 10 (`10.10.10.3/24`)** and restrict management access to the `10.10.10.0/24` subnet.
3. **Disable Unused Ports:** Place Ports 15–16 into an isolated dummy VLAN (`999`) and set Admin State to `Disabled`.
