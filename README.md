# Project Sentinel: Secure Multi-Site Enterprise Network & Traffic Monitoring Lab

## Overview
An end-to-end virtualized enterprise network lab built in **GNS3** simulating a **Headquarters (HQ)** and remote **Branch Office** connected over an untrusted WAN via an **AES-256-GCM IPsec Site-to-Site VPN**, complete with **802.1Q VLAN segmentation**, **Zero-Trust policy routing**, and **SPAN port mirroring** for network security monitoring.

![Network Topology](screenshots/01-topology.png)

## Architecture & IP Addressing Plan

| Site / Segment | VLAN ID | Subnet / CIDR | Gateway IP | Purpose |
| :--- | :--- | :--- | :--- | :--- |
| **HQ Staff** | VLAN 10 | `10.1.10.0/24` | `10.1.10.1` | Employee workstations |
| **HQ Servers** | VLAN 20 | `10.1.20.0/24` | `10.1.20.1` | Internal application/file servers |
| **HQ Management & IDS** | VLAN 99 | `10.1.99.0/24` | `10.1.99.1` | Restricted security sensor & SPAN destination |
| **Branch Users** | VLAN 30 | `10.2.30.0/24` | `10.2.30.1` | Remote branch office workstations |
| **HQ WAN Link** | — | `203.0.113.0/30` | `.1` (ISP) / `.2` (HQ) | Simulated public ISP transit |
| **Branch WAN Link** | — | `203.0.113.4/30` | `.5` (ISP) / `.6` (Branch) | Simulated public ISP transit |

## Key Technologies & Security Controls Implemented
- **Layer 2/3 Switching & Trunking:** Configured **Open vSwitch (`OVS`)** bridges with 802.1Q VLAN tagging (`VLANs 10, 20, 30, 99`) and Router-on-a-Stick sub-interfaces (`eth1.10`, `eth1.20`, `eth1.99`, `eth1.30`).
- **Encrypted Site-to-Site VPN:** Engineered a kernel-level **Linux XFRM IPsec tunnel** (`AES-256-GCM` AEAD encryption) securing all site-to-site traffic between `10.1.0.0/16` and `10.2.30.0/24` across the simulated ISP.
- **Zero-Trust Micro-Segmentation:** Enforced kernel policy routing (`ip rule prohibit`) on the perimeter gateway to permit authorized branch-to-server traffic while actively dropping unauthorized lateral movement into the Management/IDS subnet (`10.1.99.0/24`).
- **Network Security Monitoring (SPAN):** Configured switch-level port mirroring (`ovs-vsctl mirror`) on the HQ core switch to copy live inter-VLAN traffic to a dedicated IDS monitoring interface (`eth4`).

## Verification & Proof of Work
- **IPsec VPN & Policy Rules:** ![IPsec Policy](screenshots/02-ipsec-policy.png)
- **Zero-Trust Segmentation Test:** ![Segmentation Test](screenshots/03-segmentation-test.png)
- **SPAN Port Mirroring Verification:** ![SPAN Mirror](screenshots/04-span-mirror.png)
