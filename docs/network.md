# Network (UniFi)

## Gateway

| | |
| --- | --- |
| Model | UniFi Dream Router 7 (UDR7): router + Wi-Fi 7 AP in one |
| UniFi Network version | `TODO` (Settings → System) |
| LAN gateway / DNS | `192.168.1.1` |
| ISP | Verizon Fios, on WAN1 |

Other UniFi gear (switches, extra APs): `TODO`, or none.

## Networks / VLANs

| Name | VLAN | Subnet | DHCP | Purpose |
| --- | --- | --- | --- | --- |
| Trusted | 1 (native) | `192.168.1.0/24` | Server on UDR7 | My devices, NAS, Proxmox and its containers |
| IOT | 2 | `192.168.2.0/24` | Server on UDR7 | Smart-home devices (empty for now) |
| Guest | 3 | `192.168.9.0/24` | Server on UDR7 | Guest Wi-Fi |

DHCP range on Trusted: `TODO` (Settings → Networks → Trusted). Static IPs below should sit outside it.

## Wi-Fi

| SSID | Network | Bands | Security |
| --- | --- | --- | --- |
| `/home/cy` | Trusted (native) | 2.4 / 5 / 6 GHz | WPA2/WPA3 |
| `YoungGuest` | Guest | 2.4 / 5 / 6 GHz | WPA2/WPA3 |

## Fixed IPs (Trusted)

| IP | Device | How it's fixed |
| --- | --- | --- |
| `192.168.1.1` | UDR7 | — |
| `192.168.1.11` | QNAP TS-216G | `TODO: reservation in UniFi, or static on the NAS?` |
| `192.168.1.12` | Proxmox host `skull` | Static in `/etc/network/interfaces` |
| `192.168.1.21` | LXC 110 `task-tracker` | Static in the LXC's `net0` |
| `192.168.1.22` | LXC 100 `jellyfin` | Static in the LXC's `net0` |

Planned: qBittorrent LXC at `192.168.1.23` (see [plans/torrent-vpn.md](../plans/torrent-vpn.md)).

## VPN servers (remote access)

| Name | Type | Client subnet | Port |
| --- | --- | --- | --- |
| WireGuard Server 1 | WireGuard | `192.168.4.0/24` | UDP 51820 |
| Teleport | UniFi Teleport | `192.168.3.0/24` | — |

Either one puts me on the LAN from outside. The Task Tracker has no login, so the VPN is the
only way to reach it remotely.

## Port forwards

`TODO: confirm` (ideally none besides what the WireGuard server opens itself).
Jellyfin and the Task Tracker are **not** forwarded.

## DNS

`TODO`: any local DNS records on the UDR7 (**Settings → Policy Table → DNS** / Routing), and where
`personal.charlestackyoung.com` is set up and what it points to.
