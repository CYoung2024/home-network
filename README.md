# home-network

Documentation for my home lab: what runs where, how it's wired together, and how to rebuild it.

> **This repo is public.** Never commit passwords, API keys, WireGuard private keys, Discord
> webhook URLs, my public IP, or `.env` files. Private LAN addresses (`192.168.x.x`) are fine.

## At a glance

| Device | Role | IP | Notes |
| --- | --- | --- | --- |
| UniFi gateway (`TODO: model`) | Router, DHCP, DNS, firewall | `192.168.1.1` | See [docs/network.md](docs/network.md) |
| QNAP TS-216G | NAS: media storage, NFS | `192.168.1.11` | See [docs/qnap.md](docs/qnap.md) |
| `skull`: Intel NUC6i7KYK (Skull Canyon) | Proxmox VE host | `192.168.1.12` | See [docs/proxmox.md](docs/proxmox.md) |

### Services

| Service | Runs on | Address | Docs |
| --- | --- | --- | --- |
| Jellyfin | Proxmox LXC `101` (`jellyfin`) | `http://TODO:8096` | [services/jellyfin.md](services/jellyfin.md) |
| Task Tracker | Proxmox LXC `TODO` | `http://TODO` | [services/task-tracker.md](services/task-tracker.md) |

### Planned

- qBittorrent behind a VPN: [plans/torrent-vpn.md](plans/torrent-vpn.md)

## How it fits together

```mermaid
flowchart LR
    internet((Internet)) --- gw[UniFi gateway<br/>192.168.1.1]
    gw --- lan{{LAN 192.168.1.0/24}}
    lan --- qnap[QNAP TS-216G<br/>192.168.1.11]
    lan --- skull[Proxmox 'skull'<br/>192.168.1.12]
    skull --> jf[LXC 101: Jellyfin :8096]
    skull --> tt[LXC TODO: Task Tracker]
    qnap -- "NFS /Public/media (read-only)" --> skull
    skull -. "bind mount /mnt/media → /media (ro)" .-> jf
```

## Repo layout

```
docs/          one page per physical device + the network itself
services/      one page per thing I run, with how to rebuild it
plans/         things not built yet
scripts/       read-only helpers that collect inventory
docs/troubleshooting.md   problems I've hit and what fixed them
```

## Change log

| Date | Change |
| --- | --- |
| 2026-12-17 | Enabled NFS on QNAP, mounted media on Proxmox, built Jellyfin LXC with Quick Sync. Switched Proxmox to the no-subscription repo. Started this repo. |
