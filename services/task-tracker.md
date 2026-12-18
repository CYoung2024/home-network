# Task Tracker

Personal daily-routine / to-do app with Discord reminders.
Code: <https://github.com/CYoung2024/Task-Tracker>

| | |
| --- | --- |
| Host | Proxmox `skull`, LXC `TODO: ID / name` |
| How it runs | `TODO: Docker Compose, or plain Node (npm start)?` |
| Address | `http://TODO` (compose maps host port **80** → container 3000) |
| Public name | `APP_URL` = `https://personal.charlestackyoung.com` `TODO: confirm, and how HTTPS is done` |
| Data | SQLite at `./data/tasks.db` (in the repo checkout on the LXC: `TODO: path`) |
| Outbound | Needs internet access to `discord.com` for reminders |

## Security

- **No login.** Never port-forward it. Reachable only from the LAN or the VPN.
- `.env` holds the Discord webhook URL and user ID. It stays on the LXC and **must not** be committed here.

## Deploy / update

```bash
cd TODO/Task-Tracker
git pull
docker compose up -d --build
```

## Backups

Everything (tasks, history, settings including the webhook) lives in `data/`.
`TODO`: how `data/` is backed up (Proxmox backup of the LXC covers it if backups are set up).

## Notes

- Run a **single instance**: the reminder scheduler runs inside the server process every 30 s.
- If it's down when a reminder is due, it still sends it if it's back within 30 minutes.
