# Proxmox host: `skull`

| | |
| --- | --- |
| Hardware | Intel NUC6i7KYK "Skull Canyon" |
| CPU | Intel Core i7-6770HQ, 4 cores / 8 threads, 2.6 GHz |
| iGPU | Iris Pro 580 with Quick Sync (`/dev/dri/renderD128`, group `render`) |
| RAM | 16 GB (15 GiB usable), 8 GB swap |
| Disk | 1× 250 GB SATA SSD (EDGE CLX600), LVM: `root` 68 GB, `data` thin pool 137 GB |
| Network | `nic0` (1 GbE) → bridge `vmbr0`, cabled to UDR7 port 1. Wi-Fi `wlp3s0` unused |
| Hostname / IP | `skull` / `192.168.1.12/24`, gateway `192.168.1.1` (static) |
| Proxmox VE | 9.2.2, kernel 7.0.2-6-pve, Debian 13 "trixie" |
| Web UI | `https://192.168.1.12:8006` |

## Storage

| ID | Type | Size | Used for |
| --- | --- | --- | --- |
| `local` | dir (`/var/lib/vz`) | 66 GB | ISOs, container templates, backups |
| `local-lvm` | LVM-thin | 137 GB | Container disks |
| `/mnt/media` | NFS from QNAP (fstab, not a PVE storage) | — | Jellyfin media, read-only |

## Guests

| ID | Type | Name | IP | CPU / RAM / disk | Boot | Purpose |
| --- | --- | --- | --- | --- | --- | --- |
| 100 | LXC, unprivileged | `jellyfin` | `192.168.1.22` | 4 / 4 GB / 20 GB | **off** `TODO` | [Jellyfin](../services/jellyfin.md) |
| 110 | LXC, unprivileged | `task-tracker` | `192.168.1.21` | 1 / 1 GB / 8 GB | on | [Task Tracker](../services/task-tracker.md) |

No VMs. Both containers run Debian 13. Refresh this with
[`scripts/collect-proxmox.sh`](../scripts/collect-proxmox.sh).

## Package repositories

> ⚠️ **Not done yet.** As of 2026-12-17 the enterprise repos are still enabled and the free repo
> isn't added, so `apt update` gives `401 Unauthorized` and the host gets no Proxmox updates.

Fix in the UI under **skull → Updates → Repositories**: disable both `enterprise.proxmox.com`
entries, **Add → No-Subscription**. Or from the shell:

```bash
echo "Enabled: false" >> /etc/apt/sources.list.d/pve-enterprise.sources
echo "Enabled: false" >> /etc/apt/sources.list.d/ceph.sources
cat > /etc/apt/sources.list.d/proxmox.sources <<'EOF'
Types: deb
URIs: http://download.proxmox.com/debian/pve
Suites: trixie
Components: pve-no-subscription
Signed-By: /usr/share/keyrings/proxmox-archive-keyring.gpg
EOF
apt update && apt full-upgrade
```

Update the host with `apt full-upgrade` (not plain `upgrade`).

## NFS mount from the QNAP

`/etc/fstab`:

```
192.168.1.11:/Public/media  /mnt/media  nfs  ro,_netdev,nofail,soft  0  0
```

Negotiates as NFSv4.0.

- `ro`: the host (and therefore Jellyfin) can't change or delete media.
- `_netdev,nofail`: boot doesn't hang if the NAS is off.
- After editing: `systemctl daemon-reload && mount -a && ls /mnt/media` → `Movies  TV`

If the NAS reboots or the mount drops, containers that bind-mount it see an empty folder until
the mount is back **and** the container is restarted (`pct reboot 100`).

## Intel GPU tools

`intel-gpu-tools` is installed on the host. `intel_gpu_top` shows whether Jellyfin is using Quick Sync
(the **Video** row moves during a transcode).

## Backups

> ⚠️ **None configured.** There are no backup jobs.

Plan: **Datacenter → Backup → Add**, both containers, mode *Snapshot*, weekly, keep 4.
Target: `TODO` (an NFS share on the QNAP is the obvious choice, ideally on a separate share from media).
The Task Tracker's database lives inside LXC 110, so this is its only backup.
