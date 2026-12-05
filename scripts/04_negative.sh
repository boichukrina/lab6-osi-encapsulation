#!/bin/bash
# Negative checks from PC2 (run: sudo ./scripts/04_negative.sh)
cd "$(dirname "$0")/.."
{
echo "== Negative tests from PC2"
ip netns exec pc2 curl -s -o /dev/null -w "HTTP /missing.html -> %{http_code}\n" http://192.168.50.1/missing.html
ip netns exec pc2 curl -s -o /dev/null ftp://192.168.50.1/missing.txt; echo "FTP RETR missing.txt -> curl exit $? (78 = 550 file not found)"
ip netns exec pc2 curl -s -m 3 -o /dev/null -w "HTTP to 192.168.50.99 -> %{http_code}\n" http://192.168.50.99/; echo "curl exit $? (28 = timeout, host absent)"
echo "== dhclient xid in log vs capture"
grep -o 'xid=0x[0-9a-f]*' logs/dhclient.txt | sort | uniq -c
tshark -r capture/lab6_session.pcap -Y dhcp -T fields -e dhcp.id 2>/dev/null | sort | uniq -c
} | tee logs/negative_tests.txt
