# Task Tracker

Personal daily-routine / to-do app with Discord reminders.
Code: <https://github.com/CYoung2024/Task-Tracker>

|             |                                                                                                                                                                                      |
| ----------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| Host        | Proxmox `skull`, LXC **110** `task-tracker`                                                                                                                                          |
| OS          | Debian 13, unprivileged, `nesting=1,keyctl=1` (needed for Docker in LXC)                                                                                                             |
| Resources   | 1 core, 1 GB RAM, 512 MB swap, 8 GB disk; starts on boot                                                                                                                             |
| How it runs | Docker Compose, container `task-tracker-tasks-1`, restart `unless-stopped`                                                                                                           |
| Address     | `http://192.168.1.21` / `http://task.lan` (host port 80 → container 3000)                                                                                                            |
| Public name | `APP_URL` = `https://personal.charlestackyoung.com` — currently not resolvable publicly and not a UDR7 DNS record (checked 2026-12-24); `TODO: set up HTTPS/reverse proxy or tunnel` |
| Data        | SQLite at `data/tasks.db` in the checkout: `TODO: path on the LXC`                                                                                                                   |
| Outbound    | Needs internet access to `discord.com` for reminders                                                                                                                                 |

## Security

- **No login.** Never port-forward it. Reachable only from the LAN or the UniFi VPN
  (WireGuard / Teleport, see [network.md](../docs/network.md#vpn-servers-remote-access)).
- `.env` holds the Discord webhook URL and user ID. It stays on the LXC and **must not** be committed here.

## Deploy / update

```bash
pct enter 110
cd TODO/Task-Tracker
git pull
docker compose up -d --build
```

## Backups

Everything (tasks, history, settings including the webhook) lives in `data/`.
There are currently **no** Proxmox backup jobs, so nothing backs this up. See
[proxmox.md](../docs/proxmox.md#backups).

## Notes

- Run a **single instance**: the reminder scheduler runs inside the server process every 30 s.
- If it's down when a reminder is due, it still sends it if it's back within 30 minutes.
