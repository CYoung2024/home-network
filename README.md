# home-network

Documentation for my home lab: what runs where, how it's wired together, and how to rebuild it.

> **This repo is public.** Never commit passwords, API keys, WireGuard private keys, Discord
> webhook URLs, my public IP, serial numbers, MAC addresses or `.env` files.
> Private LAN addresses (`192.168.x.x`) are fine.

## At a glance

| Device | Role | IP | Notes |
| --- | --- | --- | --- |
| UniFi Dream Router 7 (UDR7) | Router, Wi-Fi, DHCP, DNS, firewall, VPN server | `192.168.1.1` | [docs/network.md](docs/network.md) |
| QNAP TS-216G | NAS: media storage (RAID 1), NFS | `192.168.1.11` | [docs/qnap.md](docs/qnap.md) |
| `skull`: Intel NUC6i7KYK (Skull Canyon) | Proxmox VE 9.2 host | `192.168.1.12` | [docs/proxmox.md](docs/proxmox.md) |

Internet: Verizon Fios on WAN1.

### Services

| Service | Runs on | Address | Docs |
| --- | --- | --- | --- |
| Jellyfin | LXC `100` `jellyfin` | `http://192.168.1.22:8096` / `http://jellyfin.lan:8096` | [services/jellyfin.md](services/jellyfin.md) |
| Task Tracker | LXC `110` `task-tracker` (Docker) | `http://192.168.1.21` / `http://task.lan` | [services/task-tracker.md](services/task-tracker.md) |

### Planned

- qBittorrent behind a VPN: [plans/torrent-vpn.md](plans/torrent-vpn.md) (next)
- Tailscale, maybe, after torrenting: [plans/tailscale.md](plans/tailscale.md)

### Open to-dos

- Proxmox: disable enterprise repos, add `pve-no-subscription` (still not done, see [proxmox.md](docs/proxmox.md#package-repositories))
- Proxmox: set up a backup job (there are none)
- Jellyfin LXC 100: turn on start-at-boot
- QNAP: decide on backups (RAID 1 is not a backup)

## How it fits together

```mermaid
flowchart LR
    internet((Internet<br/>Verizon Fios)) --- gw[UDR7<br/>192.168.1.1]
    vpn[Remote: WireGuard 192.168.4.0/24<br/>Teleport 192.168.3.0/24] -.-> gw
    gw --- trusted{{Trusted VLAN 1<br/>192.168.1.0/24}}
    gw --- iot{{IOT VLAN 2<br/>192.168.2.0/24}}
    gw --- guest{{Guest VLAN 3<br/>192.168.9.0/24}}
    trusted --- qnap[QNAP TS-216G<br/>192.168.1.11]
    trusted --- skull[Proxmox skull<br/>192.168.1.12]
    skull --> jf[LXC 100 jellyfin<br/>192.168.1.22:8096]
    skull --> tt[LXC 110 task-tracker<br/>192.168.1.21:80]
    qnap -- "NFS /Public/media (ro)" --> skull
    skull -. "bind mount /mnt/media → /media (ro)" .-> jf
```

## Repo layout

```
docs/          one page per physical device + the network itself
services/      one page per thing I run, with how to rebuild it
plans/         things not built yet
scripts/       read-only helpers that collect inventory
```

## Change log

| Date | Change |
| --- | --- |
| 2026-12-17 | Created IoT Wi-Fi, moved Android TV to IOT, isolated IOT in its own zone with one allow rule to Jellyfin. Documented UniFi global settings, zone plan, Tailscale decision. |
| 2026-12-17 | Enabled NFS on QNAP, mounted media on Proxmox, built Jellyfin LXC 100 with Quick Sync. Started this repo and filled it from `collect-proxmox.sh` + UniFi/QNAP screens. |
| 2026-12-24 | Reconciled UniFi docs with the live UDR7: DHCP pools, fixed-IP reservations, port/Wi-Fi details, Jellyfin client name, local DNS records, no port forwards, and custom firewall policies. |
