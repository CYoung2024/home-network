#!/usr/bin/env bash
# Read-only inventory of the Proxmox host and its guests, for updating docs/proxmox.md.
# Run as root on the Proxmox host:  bash collect-proxmox.sh > inventory.txt
# It changes nothing. Review the output before sharing or committing it:
# it should contain no secrets, but check for anything you'd rather not publish.

section() { printf '\n===== %s =====\n' "$1"; }

section "Host";        hostname; pveversion; uname -r
section "CPU / RAM";   lscpu | grep -E 'Model name|^CPU\(s\)'; free -h
section "Disks";       lsblk -o NAME,SIZE,TYPE,MODEL,MOUNTPOINTS
section "Storage";     pvesm status
section "Network";     ip -br addr; ip route | grep default
section "Bridges";     grep -vE '^\s*#' /etc/network/interfaces
section "fstab";       grep -vE '^\s*(#|$)' /etc/fstab
section "Mounts (NFS)"; findmnt -t nfs,nfs4
section "GPU";         ls -l /dev/dri 2>/dev/null
section "Repos";       grep -rhE '^(URIs|Suites|Components|Enabled|deb )' /etc/apt/sources.list.d/ /etc/apt/sources.list 2>/dev/null
section "Backup jobs"; grep -vE '^\s*$' /etc/pve/jobs.cfg 2>/dev/null || echo "none"

section "Containers"
pct list
for id in $(pct list | awk 'NR>1 {print $1}'); do
  section "LXC $id config"
  pct config "$id" | grep -vE '^(description|lock):'
  if pct status "$id" | grep -q running; then
    echo "--- IP inside:"; pct exec "$id" -- ip -br -4 addr show scope global 2>/dev/null
    echo "--- OS:";        pct exec "$id" -- sh -c '. /etc/os-release; echo "$PRETTY_NAME"' 2>/dev/null
    echo "--- Docker:";    pct exec "$id" -- docker ps --format '{{.Names}}  {{.Image}}  {{.Ports}}' 2>/dev/null || echo "(no docker)"
  fi
done

section "VMs"
qm list
