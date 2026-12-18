# Network (UniFi)

## Gateway

| | |
| --- | --- |
| Model | UniFi Dream Router 7 (UDR7): router + Wi-Fi 7 AP in one |
| Firmware | UniFi OS 6.0.19, Network 11.1.61 (both up to date as of 2026-12-17) |
| LAN gateway / DNS | `192.168.1.1` |
| ISP | Verizon Fios on WAN (port 4), DHCP from Verizon. IPv6 on WAN via router advertisement; LANs are IPv4 only |
| Remote management | unifi.ui.com (Site Manager) |
| Wi-Fi defaults | "Conservative" channel widths: 5 GHz 40 MHz, 6 GHz 160 MHz |

No other UniFi gear: the UDR7 is the only router, switch and access point.

## Wired ports (UDR7)

| Port | Connected to | Speed | Native VLAN | PoE |
| --- | --- | --- | --- | --- |
| 1 | Proxmox host `skull` (NUC) | 1 GbE | Trusted | PoE out on (unused, NUC isn't PoE powered) |
| 2 | QNAP TS-216G (its 2.5 GbE port) | 2.5 GbE | Trusted | — |
| 4 | WAN: Verizon Fios ONT | 1 GbE | — | — |

Ports in use allow all tagged VLANs. The UDR7's other ports are unused (two) or disabled (one).

## Networks / VLANs

| Name | VLAN | Subnet | DHCP | Purpose |
| --- | --- | --- | --- | --- |
| Trusted | 1 (native) | `192.168.1.0/24` | Server on UDR7 | My devices, NAS, Proxmox and its containers |
| IOT | 2 | `192.168.2.0/24` | Server on UDR7 | TVs and smart-home devices: Android TV |
| Guest | 3 | `192.168.9.0/24` | Server on UDR7 | Guest Wi-Fi |

DHCP range on Trusted: `TODO` (Settings → Networks → Trusted). Static IPs below should sit outside it.

## Wi-Fi

| SSID | Network | Bands | Security |
| --- | --- | --- | --- |
| `/home/cy` | Trusted (native) | 2.4 / 5 / 6 GHz | WPA2/WPA3 |
| `YoungGuest` | Guest | 2.4 / 5 / 6 GHz | WPA2/WPA3 |
| `YoungIoT` | IOT | 2.4 / 5 GHz (6 GHz off for device compatibility) | WPA2/WPA3 |

## Global network settings

**Settings → Networks** (below the networks table)

| Setting | Value | Notes |
| --- | --- | --- |
| Default Security Posture | Allow All | Networks can reach each other unless a zone/policy blocks it. Leave as is; isolate with zones instead. |
| Gateway mDNS Proxy | Auto | Passes mDNS between networks, so casting from Trusted to the TV on IOT works. If not, switch to Custom: Trusted + IOT, Google Cast. |
| IGMP Snooping | Off | |
| Spanning Tree | RSTP | |
| Rogue DHCP Server Detection | On | |

## Firewall zones

Zone-based firewall (**Settings → Zones**).

| Zone | Networks / interfaces |
| --- | --- |
| Internal | Trusted |
| External | Internet 1, Internet 2 |
| VPN | WireGuard Server 1 |
| Hotspot | Guest |
| IOT (custom) | IOT |

### Zone matrix (source → destination)

| From \ To | Internal | External | Gateway | VPN | Hotspot | DMZ | IOT |
| --- | --- | --- | --- | --- | --- | --- | --- |
| **Internal** | Allow | Allow | Allow | Allow | Allow | Allow | **Block** |
| **External** | Return | Return | Return | Return | Return | Return | Return |
| **Gateway** | Allow | Allow | — | Allow | Allow | Allow | Allow |
| **VPN** | Allow | Allow | Allow | Allow | Allow | Allow | **Block** |
| **Hotspot** | Block | Allow | Return | Block | Block | Block | Block |
| **DMZ** | Return | Allow | Return | Return | Block | Block | Block |
| **IOT** | **Block** | Allow | Allow | Block | Block | Block | Block |

So IOT devices get internet and can talk to the gateway (DHCP/DNS), and nothing else except the rule below.

### Custom policies

| ID | Name | Action | Protocol | Source | Destination | Port |
| --- | --- | --- | --- | --- | --- | --- |
| 10000 | Allow TV to reach Jellyfin | Allow | All | IOT `192.168.2.20` (Android TV) | Internal `192.168.1.22` | 8096 |

Verified 2026-12-17: the TV can reach Jellyfin and nothing else on Trusted.

**Notes**
- The rule matches the TV's IP; `192.168.2.20` is a Fixed IP reservation in UniFi, so it won't change.
- Internal → IOT is **blocked**, so phones on Trusted can't start connections to the TV. If casting
  from a phone stops working, add an *Allow* policy Internal → IOT (return traffic is fine either way).
- Jellyfin's auto-discovery is a broadcast and won't cross VLANs, so on IOT devices enter the
  server by address: `http://192.168.1.22:8096`.

## Fixed IPs (Trusted)

| IP | Device | How it's fixed |
| --- | --- | --- |
| `192.168.1.1` | UDR7 | — |
| `192.168.1.11` | QNAP TS-216G | `TODO: reservation in UniFi, or static on the NAS?` |
| `192.168.1.12` | Proxmox host `skull` | Static in `/etc/network/interfaces` |
| `192.168.1.21` | LXC 110 `task-tracker` | Static in the LXC's `net0` |
| `192.168.1.22` | LXC 100 `jellyfin` | Static in the LXC's `net0` |

Other Trusted clients (DHCP): `BEAST` (Windows desktop, Wi-Fi 6 on 6 GHz) and `Pixel` (phone, Wi-Fi 7 on 6 GHz).

In UniFi the Jellyfin LXC shows up by its MAC address. `TODO`: rename that client to `jellyfin`.

Planned: qBittorrent LXC at `192.168.1.23` (see [plans/torrent-vpn.md](../plans/torrent-vpn.md)).

## Fixed IPs (IOT)

| IP | Device | How it's fixed |
| --- | --- | --- |
| `192.168.2.20` | Android TV | Fixed IP reservation in UniFi |

## VPN servers (remote access)

| Name | Type | Client subnet | Port |
| --- | --- | --- | --- |
| WireGuard Server 1 | WireGuard | `192.168.4.0/24` | UDP 51820 |
| Teleport | UniFi Teleport | `192.168.3.0/24` | — |

WireGuard clients: `pixel` (`192.168.4.7`) and `thinkpad` (`192.168.4.6`).

Either one puts me on the LAN from outside, and Fios gives a real public IP (no CGNAT), so these work without extra tools. The Task Tracker has no login, so the VPN is the
only way to reach it remotely.

## Port forwards

`TODO: confirm` (ideally none besides what the WireGuard server opens itself).
Jellyfin and the Task Tracker are **not** forwarded.

## DNS

`TODO`: any local DNS records on the UDR7 (**Settings → Policy Table → DNS** / Routing), and where
`personal.charlestackyoung.com` is set up and what it points to.
