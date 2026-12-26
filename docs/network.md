# Network (UniFi)

## Gateway

|                         |                                                                                                                      |
| ----------------------- | -------------------------------------------------------------------------------------------------------------------- |
| Model                   | UniFi Dream Router 7 (UDR7): router + Wi-Fi 7 AP in one                                                              |
| Firmware                | UniFi OS 6.0.19, Network 11.1.61                                                                                     |
| LAN gateway / DNS       | `192.168.1.1`                                                                                                        |
| ISP                     | Verizon Fios on WAN (port 4), DHCP from Verizon. IPv6 on WAN via DHCPv6 with prefix delegation; LANs are IPv4 only   |
| Remote management       | unifi.ui.com (Site Manager)                                                                                          |
| Wi-Fi channels / widths | Currently 2.4 GHz channel 11 @ 20 MHz, 5 GHz channel 161 @ 80 MHz, 6 GHz channel 37 @ 320 MHz (channels set to auto) |

No other UniFi gear: the UDR7 is the only router, switch and access point.

## Wired ports (UDR7)

| Port       | Connected to                    | Speed   | Native VLAN | PoE                                  |
| ---------- | ------------------------------- | ------- | ----------- | ------------------------------------ |
| 1          | Proxmox host `skull` (NUC)      | 1 GbE   | Trusted     | Capable, off (NUC isn't PoE powered) |
| 2          | QNAP TS-216G (its 2.5 GbE port) | 2.5 GbE | Trusted     | —                                    |
| 3          | — (disabled)                    | —       | Trusted     | —                                    |
| 4          | WAN: Verizon Fios ONT           | 1 GbE   | —           | —                                    |
| 5 (SFP+ 1) | — (disabled)                    | —       | Trusted     | —                                    |

Ports in use allow all tagged VLANs.

## Networks / VLANs

| Name    | VLAN       | Subnet           | DHCP                                 | Purpose                                     |
| ------- | ---------- | ---------------- | ------------------------------------ | ------------------------------------------- |
| Trusted | 1 (native) | `192.168.1.0/24` | UDR7 (`192.168.1.6`–`192.168.1.254`) | My devices, NAS, Proxmox and its containers |
| IOT     | 2          | `192.168.2.0/24` | UDR7 (`192.168.2.6`–`192.168.2.254`) | TVs and smart-home devices: Android TV      |
| Guest   | 3          | `192.168.9.0/24` | UDR7 (`192.168.9.6`–`192.168.9.254`) | Guest Wi-Fi                                 |

The fixed addresses on Trusted (`.11`, `.12`, `.21`, `.22`) fall inside the DHCP pool, but they are pinned as UniFi Fixed IP reservations; the host/container configurations are static too. IOT has DHCP Guard enabled; Trusted and Guest do not.

## Wi-Fi

| SSID         | Network          | Bands                                            | Security  |
| ------------ | ---------------- | ------------------------------------------------ | --------- |
| `/home/cy`   | Trusted (native) | 2.4 / 5 / 6 GHz                                  | WPA2/WPA3 |
| `YoungGuest` | Guest            | 2.4 / 5 / 6 GHz                                  | WPA2/WPA3 |
| `YoungIoT`   | IOT              | 2.4 / 5 GHz (6 GHz off for device compatibility) | WPA2/WPA3 |

## Global network settings

**Settings → Networks** (below the networks table)

| Setting                     | Value     | Notes                                                                                                                               |
| --------------------------- | --------- | ----------------------------------------------------------------------------------------------------------------------------------- |
| Default Security Posture    | Allow All | Networks can reach each other unless a zone/policy blocks it. Leave as is; isolate with zones instead.                              |
| Gateway mDNS Proxy          | Auto      | Passes mDNS between networks, so casting from Trusted to the TV on IOT works. If not, switch to Custom: Trusted + IOT, Google Cast. |
| IGMP Snooping               | Off       |                                                                                                                                     |
| Spanning Tree               | RSTP      |                                                                                                                                     |
| Rogue DHCP Server Detection | On        |                                                                                                                                     |

## Firewall zones

Zone-based firewall (**Settings → Zones**).

| Zone         | Networks / interfaces  |
| ------------ | ---------------------- |
| Internal     | Trusted                |
| External     | Internet 1, Internet 2 |
| Gateway      | — (the UDR7 itself)    |
| VPN          | WireGuard Server 1     |
| Hotspot      | Guest                  |
| DMZ          | — (none assigned)      |
| IOT (custom) | IOT                    |

### Zone matrix (source → destination)

| From \ To    | Internal  | External | Gateway | VPN    | Hotspot | DMZ    | IOT       |
| ------------ | --------- | -------- | ------- | ------ | ------- | ------ | --------- |
| **Internal** | Allow     | Allow    | Allow   | Allow  | Allow   | Allow  | **Block** |
| **External** | Return    | Return   | Return  | Return | Return  | Return | Return    |
| **Gateway**  | Allow     | Allow    | —       | Allow  | Allow   | Allow  | Allow     |
| **VPN**      | Allow     | Allow    | Allow   | Allow  | Allow   | Allow  | **Block** |
| **Hotspot**  | Block     | Allow    | Return  | Block  | Block   | Block  | Block     |
| **DMZ**      | Return    | Allow    | Return  | Return | Block   | Block  | Block     |
| **IOT**      | **Block** | Allow    | Allow   | Block  | Block   | Block  | Block     |

### Custom policies

| Index | Name                        | Action | Protocol | Source                          | Destination             | Port / match |
| ----- | --------------------------- | ------ | -------- | ------------------------------- | ----------------------- | ------------ |
| 10000 | Block all Guest to Internal | Block  | All      | Hotspot (any)                   | Internal (any)          | Any          |
| 10000 | Block Guest to VPN          | Block  | All      | Hotspot (any)                   | VPN (any)               | Any          |
| 10000 | Allow TV to reach Jellyfin  | Allow  | All      | IOT `192.168.2.20` (Android TV) | Internal `192.168.1.22` | 8096         |

**Notes**

- Internal → IOT is **blocked**, so phones on Trusted can't start connections to the TV. If casting
  from a phone stops working, add an _Allow_ policy Internal → IOT (return traffic is fine either way).
- Jellyfin's auto-discovery is a broadcast and won't cross VLANs, so on IOT devices enter the
  server by address: `http://192.168.1.22:8096` (or `http://jellyfin.lan:8096` if the device uses
  the UDR7 for DNS).

## Fixed IPs (Trusted)

| IP             | Device                 | How it's fixed                                                            |
| -------------- | ---------------------- | ------------------------------------------------------------------------- |
| `192.168.1.1`  | UDR7                   | —                                                                         |
| `192.168.1.11` | QNAP TS-216G           | Fixed IP reservation in UniFi                                             |
| `192.168.1.12` | Proxmox host `skull`   | Static in `/etc/network/interfaces`; also a Fixed IP reservation in UniFi |
| `192.168.1.21` | LXC 110 `task-tracker` | Static in the LXC's `net0`; also a Fixed IP reservation in UniFi          |
| `192.168.1.22` | LXC 100 `jellyfin`     | Static in the LXC's `net0`; also a Fixed IP reservation in UniFi          |

## Fixed IPs (IOT)

| IP             | Device     | How it's fixed                |
| -------------- | ---------- | ----------------------------- |
| `192.168.2.20` | Android TV | Fixed IP reservation in UniFi |

## VPN servers (remote access)

| Name               | Type           | Client subnet    | Port      |
| ------------------ | -------------- | ---------------- | --------- |
| WireGuard Server 1 | WireGuard      | `192.168.4.0/24` | UDP 51820 |
| Teleport           | UniFi Teleport | `192.168.3.0/24` | —         |

WireGuard clients: `pixel` (`192.168.4.7`) and `thinkpad` (`192.168.4.6`) (confirmed in the live
WireGuard user list).

## DNS

The UDR7 is the LAN DNS server (`192.168.1.1`). Current local records (verified by querying the
UDR7 on 2026-12-24):

| Name           | Type | Target         | Where it's defined                                           |
| -------------- | ---- | -------------- | ------------------------------------------------------------ |
| `jellyfin.lan` | A    | `192.168.1.22` | UniFi client-level local DNS record on the `Jellyfin` client |
| `qnap.lan`     | A    | `192.168.1.11` | UniFi static DNS record                                      |
| `task.lan`     | A    | `192.168.1.21` | UniFi static DNS record                                      |
