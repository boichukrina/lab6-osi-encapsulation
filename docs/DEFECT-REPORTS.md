# OSI / Encapsulation Defect Report

## DEF-OSI-01 — dhclient logs DHCPREQUEST xid with swapped bytes
- Severity/Priority: Minor / Low
- Environment: Ubuntu VM, ISC dhclient 4.4.3-P1, netns pc2
- Steps: `ip netns exec pc2 dhclient -v -1 eth0`; compare `xid=` in the log with `dhcp.id` in the capture.
- Expected: the same transaction ID everywhere.
- Actual: DISCOVER and ACK logged as 0xb22fcb5d, REQUEST logged as 0x5dcb2fb2; all four packets on the wire carry 0xb22fcb5d.
- Impact: log only, lease is obtained; misleading during troubleshooting.
- Recommendation: check xid against the capture. Status: Open (client-side defect).

## DEF-OSI-02 — packet capture fails when writing into the home directory under sudo
- Severity/Priority: Minor / Medium
- Steps: `sudo tcpdump -i lan6 -Z root -w capture/x.pcap` → Segmentation fault; `sudo tshark -i lan6 -w capture/x.pcap` → "could not be opened: Permission denied".
- Expected: capture file is written.
- Actual: 0 packets saved.
- Workaround: write to `/tmp/lab6_session.pcap` and copy to `capture/` (implemented in `02_session.sh`). Status: Fixed (workaround).

## DEF-OSI-03 — NetworkManager tries to activate a connection on veth lan6
- Severity/Priority: Trivial / Low
- Actual: repeated "Connection failed — Activation of network connection failed" notifications while lan6 is up.
- Impact: no effect on traffic; disturbs work and screenshots.
- Recommendation: `nmcli device set lan6 managed no` or `unmanaged-devices=interface-name:lan6` in NetworkManager config. Status: Open.
