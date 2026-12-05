# OSI / Encapsulation Test Plan

| | |
|---|---|
| Project | Lab 6: OSI model, encapsulation of an HTTP session |
| Author | Бойчук Ірина Ігорівна, ІО-33 |
| Object under test | Protocol stack of a PC2 → PC1 session: DHCP, ARP, IPv4/ICMP, TCP/UDP, HTTP, FTP, DNS, NAT |

## 1. Scope
In scope: address assignment (DHCP), default gateway, L2 address resolution (ARP), reachability (ICMP), HTTP session to the router page, layer-by-layer decomposition of frames, FTP session, DNS + HTTP through NAT, negative scenarios.
Out of scope: HTTPS/TLS, IPv6, performance.

## 2. Environment
Ubuntu VM `boichuk-io33`; PC2 = netns `pc2`; veth `lan6`/`eth0`; isc-dhcp-server 4.4.3, python3 http.server, vsftpd 3.0.5, tshark, curl 8.5.0. PC2 has no GUI, so curl is used as the browser.

## 3. Approach
| Area | Approach |
|---|---|
| Recording | one session recorded on `lan6` by tshark (`02_session.sh`) |
| Analysis | `03_analyze.sh`: protocol hierarchy, layer list (`-V`), header sizes, hex dump, TCP conversations |
| Encapsulation | header sizes must add up to the frame length |
| NAT | the same connection captured on `enp0s3`, conntrack entry |
| Negative | missing HTTP resource, missing FTP file, absent host, log vs capture consistency |

## 4. Entry / exit criteria
Entry: stand is up (`01_stand_up.sh`), services listen on 67/udp, 80/tcp, 21/tcp.
Exit: all test cases executed; every OSI layer is confirmed by at least one captured frame; each failed case has a defect.

## 5. Risks
PC2 has no GUI (browser replaced by curl); NetworkManager interferes with veth; capture tools cannot write into the home directory under sudo (capture is written to /tmp and copied).
