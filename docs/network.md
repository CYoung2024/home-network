# Network (UniFi)

## Gateway

| | |
| --- | --- |
| Model | `TODO` (e.g. UDM Pro, UCG Ultra, UDR) |
| UniFi Network version | `TODO` (Settings → System) |
| LAN gateway / DNS | `192.168.1.1` |
| ISP | `TODO` |

Other UniFi gear (switches, APs): `TODO`

## Networks / VLANs

| Name | VLAN | Subnet | DHCP range | Purpose |
| --- | --- | --- | --- | --- |
| Default | 1 (untagged) | `192.168.1.0/24` | `TODO` | Everything, for now |

## Static IPs and DHCP reservations

Keep anything that other things point at (NAS, Proxmox, containers people bookmark) on a fixed address.
Either reserve it in UniFi (**Client → Settings → Fixed IP Address**) or give it a static IP outside the DHCP range.

| IP | Device | How it's fixed |
| --- | --- | --- |
| `192.168.1.1` | UniFi gateway | — |
| `192.168.1.11` | QNAP TS-216G | `TODO: reservation or static?` |
| `192.168.1.12` | Proxmox host `skull` | Static (set at Proxmox install) |
| `TODO` | LXC 101 `jellyfin` | `TODO` |
| `TODO` | Task Tracker LXC | `TODO` |

## VPN / remote access

`TODO`: how I get into the LAN from outside (UniFi WireGuard server, Teleport, Tailscale…).
The Task Tracker has no login, so it must only be reachable from the LAN or the VPN.

## Port forwards

`TODO` (ideally none). Jellyfin and the Task Tracker are **not** forwarded.

## DNS

`TODO`: any local DNS records in UniFi (**Settings → Routing → DNS**), and the
`personal.charlestackyoung.com` record used by the Task Tracker (where it's hosted, what it points to).
