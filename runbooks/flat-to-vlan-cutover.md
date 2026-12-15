# Runbook: Zero-Lockout Migration from Flat LAN to Multi-VLAN Architecture

## Objective
Migrate an active flat untagged network (Sophos Firewall, TP-Link Omada Switch/Controller, Office 1 D-Link L2 Switch, and 4x Omada APs) to a 6-VLAN segmented architecture without losing management access during cutover.

---

## Phase 1: Pre-Cutover Preparation (Zero Downtime)
1. **Reserve a Physical Out-of-Band Management Port:**
   - Assign **Port 24** on the Omada Core Switch as an untagged `VLAN 10 (MGMT)` access port so a laptop plugged directly into Port 24 always gets `10.10.10.x` DHCP access regardless of trunk state.
2. **Backup All Existing Configurations:**
   - Export encrypted config backups from **Sophos Firewall**, **Omada Controller**, and **D-Link L2 Switch**.
3. **Lower DHCP Lease Times (24 Hours Prior):**
   - Temporarily drop the legacy flat LAN DHCP lease duration to `30 minutes` so endpoints pick up new VLAN IP ranges rapidly after cutover.

---

## Phase 2: Configure Upstream Sophos Firewall (Non-Disruptive)
1. **Create Security Zones:** `MGMT_ZONE`, `SERVER_ZONE`, `LAN_ZONE`, `VOICE_ZONE`, `IOT_ZONE`, `GUEST_ZONE`.
2. **Create 802.1Q Sub-Interfaces on `Port1`:**
   - Add `Port1.10` (`10.10.10.1/24`) through `Port1.99` (`10.10.99.1/24`) while keeping the legacy flat IP active until Phase 4.
3. **Configure DHCP Scopes & Static Reservations:**
   - Create `DHCP_MGMT_10` through `DHCP_GUEST_99` and reserve static IPs for the Omada Controller (`10.10.10.10`), switches (`10.10.10.2–3`), APs (`10.10.10.11–14`), Windows Servers (`10.10.20.10`), and HP/Epson printers (`10.10.20.20–25`).
4. **Stage Inter-VLAN Firewall Rules (Top-Down):**
   - Enable `BLOCK_GUEST_TO_INTERNAL` (Rule #1), `ALLOW_GUEST_INTERNET` (Rule #2), `BLOCK_IOT_TO_INTERNAL` (Rule #3), `ALLOW_STAFF_PRINTING` (Rule #4), and `ALLOW_STAFF_AD_FILES` (Rule #5).

---

## Phase 3: Configure Switching & Wireless Profiles
1. **Omada Controller (`Settings -> Wired Networks -> LAN`):**
   - Create VLANs `10, 20, 30, 40, 50, 99` and build the `TRUNK-*` and `ACCESS-*` switch port profiles.
2. **Omada Wireless (`Settings -> Wireless Networks`):**
   - Map `Corp-WiFi` -> `VLAN 30` and `Guest-WiFi` -> `VLAN 99` (enable **Guest Network** client isolation).
3. **Office 1 D-Link Switch:**
   - Pre-configure VLANs `10, 20, 30, 40, 99` in `802.1Q VLAN`, assign access ports (`Ports 3–4` -> VLAN 20 Printers, `Ports 5–12` -> VLAN 30 Staff), and save configuration.

---

## Phase 4: Trunk Cutover & Verification Window
1. **Enable Trunking on D-Link (`Port 1` & `Port 2`) and Omada Switch (`Ports 1–5`):**
   - Set Native/Untagged VLAN = `10 (MGMT)` and Tagged VLANs per the port matrix.
2. **Migrate Management Devices to `10.10.10.0/24`:**
   - Renew DHCP leases on Omada Controller, Switches, and APs; verify all 4 APs show **Connected** in Omada Controller under `10.10.10.11–14`.
3. **Remove Legacy Flat Subnet & `VLAN 1` Membership:**
   - Remove the temporary legacy IP alias from Sophos `Port1` and strip `VLAN 1` from all active switch ports.
4. **Run Validation Suite:**
   - Connect test client to `Guest-WiFi` and execute `./scripts/verify-isolation.sh`.

---

## Rollback Procedure (If Management Access Is Lost)
1. Plug admin laptop into reserved **Omada Port 24** (`10.10.10.x`) or console into Sophos Firewall.
2. Revert Omada `Port 1` and D-Link `Port 1` back to untagged `VLAN 1` and re-enable the legacy flat DHCP scope on Sophos `Port1` (restores full flat connectivity in `< 3 minutes`).
