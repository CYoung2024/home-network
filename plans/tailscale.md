# Plan: Tailscale (maybe)

**Status:** not needed yet. Revisit **after** the torrent/VPN setup is working and verified.

## Do I need it?

Remote access is already covered by the UDR7's **WireGuard Server 1** and **Teleport**, and
Verizon Fios gives a real public IP (no CGNAT). Tailscale is only worth adding for:

- sharing one service with someone without giving them the whole LAN
- remote access that still works while the UDR7 is down or updating
- `tailscale serve` for easy HTTPS on the Task Tracker

## Why after torrenting

- The torrent setup doesn't depend on it.
- On the same box as qBittorrent, Tailscale traffic could get routed into the commercial VPN or
  blocked by its kill switch. Building one at a time makes problems easy to pin down.

## If I add it

- Its own small LXC (Debian 13, 1 core, 512 MB), acting as a **subnet router** for `192.168.1.0/24`.
- Do **not** install it on the qBittorrent container.
- Unprivileged LXC needs `/dev/net/tun` passed through.
