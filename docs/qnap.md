# QNAP TS-216G

| | |
| --- | --- |
| IP | `192.168.1.11` |
| CPU | 4-core ARM Cortex-A55 2.0 GHz, Mali-G52 GPU |
| RAM | 4 GB, soldered, not upgradable |
| Drives | 2 bays, **RAID 1**. Drive sizes / models: `TODO` (Storage & Snapshots) |
| OS | QTS 5.2.11.3683 |
| Network | 1× 1 GbE + 1× 2.5 GbE. Which one is plugged in: `TODO` |

**Role:** storage only. It's too weak to transcode for Jellyfin, so media is served from here over NFS
and played/transcoded by the Proxmox box. See the reasoning in [services/jellyfin.md](../services/jellyfin.md).

## Shared folders

| Share | Path on NAS | Contents |
| --- | --- | --- |
| Public | `/Public` | `media/` (Movies, TV), `@Recycle` |
| `TODO` (others?) | | |

Media layout (Jellyfin expects movies and shows in separate folders):

```
/Public/media/
├── Movies/   Title (Year).mkv  or  Title (Year)/Title (Year).mkv
└── TV/       Show (Year)/Season 01/Show S01E01.mkv
```

## NFS

**Control Panel → Network & File Services → Win/Mac/NFS/WebDAV → NFS Service**

- [x] Enable Network File System (NFS) service
- [x] NFSv2 and NFSv3 (needed for `showmount -e` to work)
- [x] NFSv4
- [ ] NFSv4.1, RDMA: off
- Advanced options: defaults

**Privilege → Shared Folders → Public → Edit Shared Folder Permissions → NFS host access**

| Host | Access | Squash |
| --- | --- | --- |
| `192.168.1.12` (Proxmox) | Read only | Squash all users |

Check from Proxmox:

```bash
showmount -e 192.168.1.11
# Export list for 192.168.1.11:
# /Public 192.168.1.12
```

## Backups

`TODO`: nothing yet. RAID 1 protects against one drive dying, **not** against deletion, ransomware
or the NAS failing. Options: HBS 3 to a USB drive, or to cloud storage for the irreplaceable stuff.
