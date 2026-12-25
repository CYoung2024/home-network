# Jellyfin

| | |
| --- | --- |
| Host | Proxmox `skull`, LXC **100** `jellyfin` |
| OS | Debian 13 (trixie), unprivileged, `nesting=1` |
| Resources | 4 cores, 4096 MB RAM, 4096 MB swap, 20 GB disk on `local-lvm` |
| Web UI / apps | `http://192.168.1.22:8096` (also `http://jellyfin.lan:8096` via UDR7 local DNS; 8920 = HTTPS, unused) |
| Media | QNAP `/Public/media` → host `/mnt/media` → container `/media` (read-only) |
| Transcoding | Intel Quick Sync (QSV) on the Iris Pro 580 |

## Why Proxmox and not the QNAP

The TS-216G has a low-power ARM CPU and 4 GB of soldered RAM, and Jellyfin can't reliably use its
video engine. The i7-6770HQ has Quick Sync, which handles H.264 and 8-bit HEVC in hardware.
The NAS stays a NAS.

**Limitation:** Skylake can't fully decode **10-bit HEVC** (most 4K HDR files). If a client can't
direct-play those, the transcode lands on the CPU and may stutter. Use clients that direct-play 4K
(Shield, Apple TV, recent TV apps) or keep 1080p versions.

## Container config

`/etc/pve/lxc/100.conf` (the relevant lines):

```
mp0: /mnt/media,mp=/media,ro=1
dev0: /dev/dri/renderD128,gid=992
net0: name=eth0,bridge=vmbr0,firewall=1,gw=192.168.1.1,ip=192.168.1.22/24,type=veth
```

`gid=992` is the `render` group **inside** the container (`getent group render`).

Network: static `192.168.1.22/24` on `vmbr0`, gateway `192.168.1.1`. It is also a Fixed IP
reservation in UniFi, with the local DNS name `jellyfin.lan` (see [network.md](../docs/network.md#dns)).

## Install (inside the container)

```bash
apt update && apt install -y curl
curl -fsSL https://repo.jellyfin.org/install-debuntu.sh | bash
usermod -aG render jellyfin

# check hardware acceleration: should list the iHD driver + H264/HEVC profiles
/usr/lib/jellyfin-ffmpeg/vainfo --display drm --device /dev/dri/renderD128

# check media is visible to the service user
sudo -u jellyfin ls /media      # Movies  TV
```

## Libraries

| Library | Type | Folder |
| --- | --- | --- |
| Movies | Movies | `/media/Movies` |
| Shows | Shows | `/media/TV` |

## Playback settings

**Dashboard → Playback → Transcoding**

- Hardware acceleration: **Intel QuickSync (QSV)**
- Hardware decoding: **H264, HEVC, MPEG2, VC1, VP8**
- Left **off**: HEVC 10bit, VP9 10bit, AV1 (not supported on Skylake), low-power encoders, HEVC encoding
- Tone mapping: on (OpenCL)

## If `/media` is empty

Check each layer in order:

1. Host: `ls /mnt/media` should show `Movies  TV`. If not, `mount -a` (see [proxmox.md](../docs/proxmox.md#nfs-mount-from-the-qnap)).
2. Host: `pct config 100 | grep mp0` should show the bind mount.
3. Container: `sudo -u jellyfin ls /media`.

A container only sees a host mount that existed when it started, so after fixing the host mount, `pct reboot 100`.

## Checking it works

Play a 1080p H.264 file and drop the player quality to 720p / 4 Mbps to force a transcode.
On the host, `intel_gpu_top` should show the **Video** engine busy while CPU stays low.

## Users and clients

| Device | Network | How it connects |
| --- | --- | --- |
| Android TV | IOT (`192.168.2.20`), allowed by UniFi policy 10000 | Jellyfin app, server entered as `http://192.168.1.22:8096` (no auto-discovery across VLANs) |

`TODO`: Jellyfin accounts, other devices.

## Start on boot

LXC 100 does **not** have `onboot: 1` yet, so Jellyfin stays off after a host reboot. Fix:

```bash
pct set 100 -onboot 1 -startup order=2,up=30
```

## Rebuild checklist

1. NFS mount on host (see [proxmox.md](../docs/proxmox.md)), `ls /mnt/media` shows files
2. Create LXC, add `mp0` and `dev0` lines, fix `gid`
3. Install Jellyfin, add `jellyfin` to `render`
4. Restore config, or re-add libraries and transcoding settings above
5. Snapshot the container
