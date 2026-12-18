# Plan: qBittorrent behind a VPN

**Status:** not built yet. Deciding between the two options below.

## Requirements

- Downloads land in `/Public/media` on the QNAP so Jellyfin picks them up.
- All torrent traffic goes through a VPN, with a kill switch (no traffic if the VPN drops).
- Jellyfin keeps its **read-only** view of the media.

## Option 1: VPN on the UniFi gateway

- Add the VPN provider as a **WireGuard VPN client** on the gateway.
- **Settings → Policy Table → Create New Policy → Route** (Network 9.4), or
  **Settings → Policy Engine → Policy-Based Routes** (9.3):
  interface = the VPN tunnel, **kill switch on**, source = the qBittorrent LXC (planned `192.168.1.23`), destination = any. UDR7 supports this.
- qBittorrent runs in its **own LXC on Proxmox** so it has its own IP to route by.
  (On the QNAP it would share the NAS's IP, sending all NAS traffic through the VPN.)
- Needs a **read-write** NFS export to `192.168.1.12` and UID/GID mapping for the unprivileged LXC.
- Downside: router VPNs usually can't do port forwarding, so fewer peers / weaker seeding.

## Option 2: gluetun + qBittorrent on the QNAP (Container Station)

- `qmcgaw/gluetun` holds the VPN; `linuxserver/qbittorrent` uses `network_mode: service:gluetun`,
  so if the tunnel drops qBittorrent has no network at all.
- Writes straight to the NAS disks, no NFS write permissions needed. Both images support ARM64.
- Supports port forwarding with providers that offer it (ProtonVPN, AirVPN).

## Either way

- VPN provider with WireGuard configs: `TODO: which one`
- **Verify the kill switch.** Check the torrent client's public IP is the VPN's, then drop the
  tunnel and confirm traffic stops. (UniFi users have reported the kill switch not working.)
- Later: Sonarr / Radarr to download and rename into `Movies/` and `TV/`.
