# OSI / Encapsulation Test Cases

| ID | Title | Steps | Expected | Actual | Status |
|---|---|---|---|---|---|
| TC-OSI-01 | DHCP address for PC2 | `dhclient -v -1 eth0` in pc2 | DORA, address from .50–.100 | DORA, 192.168.50.50, xid 0xb22fcb5d | Passed |
| TC-OSI-02 | Default gateway | `route -n` in pc2 | 0.0.0.0 via 192.168.50.1 | UG 192.168.50.1 | Passed |
| TC-OSI-03 | Ping PC1 → PC2 | `ping -c 4 192.168.50.50` | 0 % loss | 4/4, 0 %, avg 0.112 ms | Passed |
| TC-OSI-04 | ARP on first unicast exchange | capture, `ip neigh` | request + reply, entries REACHABLE | 1 request, 1 reply, both REACHABLE | Passed |
| TC-OSI-05 | HTTP GET to the router page | `curl -v http://192.168.50.1/` | 200 OK | 200, index.html 205 B | Passed |
| TC-OSI-06 | Encapsulation of the GET frame | tshark fields frame/ip/tcp lengths | Eth 14 + IP 20 + TCP + HTTP = frame length | 14 + 20 + 32 + 75 = 141 | Passed |
| TC-OSI-07 | FTP anonymous download | `curl ftp://192.168.50.1/lab6.txt` | 230, 226, 41-byte file | 230, 226, 41 B over data connection 34846 → 42322 | Passed |
| TC-OSI-08 | DNS + HTTP via NAT | `curl http://example.com/` in pc2, tshark on enp0s3 | A record, 200, source on WAN = 10.0.2.15 | 104.20.23.154, 200, src 10.0.2.15 | Passed |
| TC-OSI-09 | HTTP: missing resource | `curl http://192.168.50.1/missing.html` | 404 | 404 | Passed |
| TC-OSI-10 | FTP: missing file | `curl ftp://192.168.50.1/missing.txt` | 550 | 550 (curl exit 78) | Passed |
| TC-OSI-11 | Absent host | `curl -m 3 http://192.168.50.99/` | timeout, no hang | timeout (curl exit 28) | Passed |
| TC-OSI-12 | dhclient log consistency | compare xid in log and capture | same xid | REQUEST logged as 0x5dcb2fb2, wire 0xb22fcb5d | Failed -> DEF-OSI-01 |
