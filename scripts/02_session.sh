#!/bin/bash
# One recorded session: DHCP -> route -> ping -> HTTP -> FTP -> DNS+HTTP via NAT
# Run: sudo ./scripts/02_session.sh
cd "$(dirname "$0")/.."
P=/tmp/lab6_session.pcap
ip netns exec pc2 dhclient -r eth0 2>/dev/null; ip netns exec pc2 ip addr flush dev eth0
rm -f $P; ip neigh flush dev lan6; ip netns exec pc2 ip neigh flush all
tshark -i lan6 -q -c 3000 -a duration:90 -w $P 2>/dev/null &
TD=$!; sleep 2
ip netns exec pc2 dhclient -v -1 eth0 > logs/dhclient.txt 2>&1
IP2=$(ip netns exec pc2 ip -4 -o addr show eth0 | awk '{print $4}' | cut -d/ -f1)
echo "== PC2 address: $IP2"
ip netns exec pc2 route -n | tee logs/pc2_route.txt
ping -c 4 $IP2 | tee logs/ping_pc1_pc2.txt | tail -2
ip netns exec pc2 curl -sv http://192.168.50.1/ -o logs/http_body.html 2> logs/http_curl.txt
ip netns exec pc2 curl -sv ftp://192.168.50.1/lab6.txt -o logs/ftp_file.txt 2> logs/ftp_curl.txt
ip netns exec pc2 curl -sv http://example.com/ -o /dev/null 2> logs/http_ext_curl.txt
sleep 2; kill $TD; wait $TD 2>/dev/null
ip neigh show dev lan6 > logs/pc1_arp.txt
ip netns exec pc2 ip neigh > logs/pc2_arp.txt
cp $P capture/ && chown -R ${SUDO_USER:-user}: capture logs
echo "== capture: $(tshark -r $P 2>/dev/null | wc -l) packets"; ls -l capture
