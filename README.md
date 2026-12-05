# Lab 6 — OSI model and encapsulation of an HTTP session

Бойчук Ірина Ігорівна, ІО-33. «Тестування та контроль якості (QA) вбудованих систем».

Stand: PC1 = Ubuntu VM `boichuk-io33` (router: isc-dhcp-server, NAT/MASQUERADE, HTTP on 192.168.50.1:80, vsftpd :21), PC2 = network namespace `pc2` connected by veth (`lan6` ↔ `eth0`, 192.168.50.0/24).

| Path | Content |
|---|---|
| `scripts/01_stand_up.sh` | netns + veth, NAT, dhcpd, HTTP server, anonymous FTP |
| `scripts/02_session.sh` | one recorded session: DHCP → route -n → ping → HTTP → FTP → DNS + HTTP via NAT |
| `scripts/03_analyze.sh` | offline tshark analysis (protocol hierarchy, layers, sizes, hex, conversations) |
| `scripts/04_negative.sh` | negative checks: HTTP 404, FTP 550, absent host, dhclient xid |
| `config/dhcpd_lab6.conf` | DHCP server config (pool 192.168.50.50–100, router 192.168.50.1) |
| `www/index.html` | router web page |
| `capture/lab6_session.pcap` | the recorded session, 74 frames |
| `logs/` | dhclient, route, ping, curl -v outputs and tshark analysis results |
| `docs/` | `TEST-PLAN.md`, `TEST-CASES.md`, `DEFECT-REPORTS.md` |
| `report/` | lab report (PDF) |

Run order: `sudo ./scripts/01_stand_up.sh`, `sudo ./scripts/02_session.sh`, `./scripts/03_analyze.sh`, `./scripts/04_negative.sh`.

Key results: DHCP DORA → PC2 192.168.50.50, default gateway 192.168.50.1, ping 4/4; one ARP request/reply; HTTP GET frame 141 B = Ethernet 14 + IPv4 20 + TCP 32 + HTTP 75; FTP anonymous RETR of a 41-byte file over a separate data connection; DNS (UDP 53) + HTTP to example.com via NAT (source on WAN = 10.0.2.15). 12 test cases: 11 Passed, 1 Failed (DEF-OSI-01).
