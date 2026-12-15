# ADR 0001: Centralize Inter-VLAN Routing and DHCP on Sophos Firewall

- **Status:** Accepted
- **Date:** 2026-12-15

## Context
Both the Sophos Firewall and managed Layer 2+/3 switches can handle inter-VLAN routing, while the Omada Controller can optionally manage DHCP if an Omada gateway is present. In our topology, Sophos is the upstream edge firewall and existing DHCP authority.

## Decision
Terminate all 802.1Q VLAN sub-interfaces (`Port1.10`–`Port1.99`) and host all six DHCP pools directly on the **Sophos Firewall** (Router-on-a-Stick model). Configure the TP-Link Omada and D-Link switches strictly as Layer 2 VLAN switches.

## Consequences
- **Positive:** Every inter-VLAN packet traverses Sophos's stateful firewall engine, enabling granular zone-to-zone ACLs, IPS inspection, and centralized logging.
- **Negative:** Inter-VLAN traffic (such as Staff-to-Printer printing) hairpin-routes through the `Port1` trunk link; mitigated by Gigabit full-duplex trunking and low print-job bandwidth overhead.
