# home-network

Documentation for my home network.

> **This repo is public.** Never commit passwords, API keys, WireGuard private keys, Discord
> webhook URLs, my public IP, serial numbers, MAC addresses or `.env` files.
> Private LAN addresses (`192.168.x.x`) are fine.

## Devices

| Device                                  | Role                                           | IP             | Notes                              |
| --------------------------------------- | ---------------------------------------------- | -------------- | ---------------------------------- |
| UniFi Dream Router 7 (UDR7)             | Router, Wi-Fi, DHCP, DNS, firewall, VPN server | `192.168.1.1`  | [docs/network.md](docs/network.md) |
| QNAP TS-216G                            | NAS: media storage (RAID 1), NFS               | `192.168.1.11` | [docs/qnap.md](docs/qnap.md)       |
| `skull`: Intel NUC6i7KYK (Skull Canyon) | Proxmox VE 9.2 host                            | `192.168.1.12` | [docs/proxmox.md](docs/proxmox.md) |

Internet: Verizon Fios on WAN1.

## Services

| Service      | Runs on                           | Address                                                 | Docs                                                 |
| ------------ | --------------------------------- | ------------------------------------------------------- | ---------------------------------------------------- |
| Jellyfin     | LXC `100` `jellyfin`              | `http://192.168.1.22:8096` / `http://jellyfin.lan:8096` | [services/jellyfin.md](services/jellyfin.md)         |
| Task Tracker | LXC `110` `task-tracker` (Docker) | `http://192.168.1.21` / `http://task.lan`               | [services/task-tracker.md](services/task-tracker.md) |

## Planned

- qBittorrent behind a VPN: [plans/torrent-vpn.md](plans/torrent-vpn.md) (next)
- Tailscale, maybe, after torrenting: [plans/tailscale.md](plans/tailscale.md)

## Open to-dos

- Proxmox: disable enterprise repos, add `pve-no-subscription` (still not done, see [proxmox.md](docs/proxmox.md#package-repositories))
- Proxmox: set up a backup job (there are none)
- Jellyfin LXC 100: turn on start-at-boot
- QNAP: decide on backups (RAID 1 is not a backup)

## Repo layout

```
docs/          one page per physical device + the network itself
services/      one page per thing I run, with how to rebuild it
plans/         things not built yet
scripts/       read-only helpers that collect inventory
```
