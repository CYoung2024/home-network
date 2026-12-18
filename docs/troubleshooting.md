# Troubleshooting log

Problems I've hit, what caused them, and what fixed them.

## `showmount -e` → `clnt_create: RPC: Unable to receive`
**Cause:** NFS was turned off entirely on the QNAP.
**Fix:** Enable NFS service + NFSv2/v3 + NFSv4 on the QNAP, Apply. `showmount` only speaks NFSv3.

## `mount.nfs: access denied by server`
**Cause:** wrong path. Only `/Public` was exported; there was no `/media` share.
**Fix:** `showmount -e 192.168.1.11` and use exactly what it lists (case-sensitive).
Media is a subfolder: `192.168.1.11:/Public/media`.

## Jellyfin LXC: `Temporary failure resolving 'deb.debian.org'`
**Cause:** not DNS. `eth0` was `DOWN` with no IP: `net0` had been left on Static with no address.
**Fix:** container → Network → net0 → IPv4 **DHCP** (or a real static + gateway `192.168.1.1`), reboot.
Diagnose with `ip a`, `ip route`, `ping 1.1.1.1`, `cat /etc/resolv.conf`.

## Proxmox `apt update` → `401 Unauthorized` from `enterprise.proxmox.com`
**Cause:** enterprise repos are on by default and need a subscription.
**Fix:** disable them and add the `pve-no-subscription` repo (see [proxmox.md](proxmox.md)).

## Jellyfin shows nothing under `/media`
**Cause:** the NFS line was never added to `/etc/fstab`, so `/mnt/media` on the host was empty.
**Fix:** add the fstab line, `systemctl daemon-reload && mount -a`, then `pct reboot 100`
(a container only sees a host mount that existed when it started).
Check in order: host `ls /mnt/media` → `pct config 100 | grep mp0` → container `sudo -u jellyfin ls /media`.
