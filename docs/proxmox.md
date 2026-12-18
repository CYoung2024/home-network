# Proxmox host: `skull`

| | |
| --- | --- |
| Hardware | Intel NUC6i7KYK "Skull Canyon" |
| CPU | Intel Core i7-6770HQ, 4 cores / 8 threads, 2.6 GHz |
| iGPU | Iris Pro 580 with Quick Sync (`/dev/dri/renderD128`) |
| RAM | `TODO` |
| Storage | `TODO` (run `lsblk`) |
| Hostname / IP | `skull` / `192.168.1.12` |
| Proxmox VE | `TODO: run pveversion` (Debian 13 "trixie" base) |
| Web UI | `https://192.168.1.12:8006` |

## Guests

| ID | Type | Name | IP | Purpose |
| --- | --- | --- | --- | --- |
| 101 | LXC | `jellyfin` | `TODO` | [Jellyfin](../services/jellyfin.md) |
| `TODO` | LXC | `TODO` | `TODO` | [Task Tracker](../services/task-tracker.md) |

Run [`scripts/collect-proxmox.sh`](../scripts/collect-proxmox.sh) on the host to refresh this table.

## Package repositories

No subscription, so the enterprise repos are disabled (they return `401 Unauthorized`) and the
free repo is used instead. Done in the UI under **skull → Updates → Repositories**:

- `enterprise.proxmox.com/debian/pve`: **disabled**
- `enterprise.proxmox.com/debian/ceph-squid`: **disabled**
- `download.proxmox.com/debian/pve` `pve-no-subscription`: **enabled**

Update the host with `apt update && apt full-upgrade` (not plain `upgrade`).

## NFS mount from the QNAP

`/etc/fstab`:

```
192.168.1.11:/Public/media  /mnt/media  nfs  ro,_netdev,nofail,soft  0  0
```

- `ro`: the host (and therefore Jellyfin) can't change or delete media.
- `_netdev,nofail`: boot doesn't hang if the NAS is off.
- After editing: `systemctl daemon-reload && mount -a && ls /mnt/media` → `Movies  TV`

If the NAS reboots or the mount drops, containers that bind-mount it see an empty folder until
the mount is back **and** the container is restarted (`pct reboot 101`).

## Intel GPU tools

`intel-gpu-tools` is installed on the host. `intel_gpu_top` shows whether Jellyfin is using Quick Sync
(the **Video** row moves during a transcode).

## Backups

`TODO`: Proxmox backup jobs (**Datacenter → Backup**), where they're stored, retention.
At minimum, snapshot LXC 101 after Jellyfin is working.
