#!/bin/bash
# PC1 = this VM (router, DHCP, NAT, HTTP, FTP); PC2 = network namespace pc2
# Run: sudo ./scripts/01_stand_up.sh
set -e
cd "$(dirname "$0")/.."
WAN=enp0s3
ip netns add pc2 2>/dev/null || true
ip link show lan6 >/dev/null 2>&1 || ip link add lan6 type veth peer name eth0 netns pc2
ip addr flush dev lan6
ip addr add 192.168.50.1/24 dev lan6
ip link set lan6 up
nmcli dev set lan6 managed no 2>/dev/null || true
ip netns exec pc2 ip link set lo up
ip netns exec pc2 ip addr flush dev eth0
ip netns exec pc2 ip link set eth0 up
# NAT (lab 4)
sysctl -qw net.ipv4.ip_forward=1
iptables -t nat -C POSTROUTING -s 192.168.50.0/24 -o $WAN -j MASQUERADE 2>/dev/null || iptables -t nat -A POSTROUTING -s 192.168.50.0/24 -o $WAN -j MASQUERADE
iptables -C FORWARD -i lan6 -o $WAN -j ACCEPT 2>/dev/null || iptables -I FORWARD -i lan6 -o $WAN -j ACCEPT
iptables -C FORWARD -i $WAN -o lan6 -m conntrack --ctstate RELATED,ESTABLISHED -j ACCEPT 2>/dev/null || iptables -I FORWARD -i $WAN -o lan6 -m conntrack --ctstate RELATED,ESTABLISHED -j ACCEPT
# DHCP server (lab 3), config copy in config/dhcpd_lab6.conf
touch /var/lib/dhcp/dhcpd.leases4
pkill dhcpd 2>/dev/null || true; sleep 1
dhcpd -q -cf /etc/dhcp/dhcpd_lab4.conf -lf /var/lib/dhcp/dhcpd.leases4 -pf /run/dhcpd.pid lan6
# HTTP server = "router web page"
pkill -f "http.server 80" 2>/dev/null || true
nohup python3 -m http.server 80 --bind 192.168.50.1 --directory www > logs/http_server.txt 2>&1 &
# FTP server (anonymous, read-only)
sed -i 's/^anonymous_enable=NO/anonymous_enable=YES/' /etc/vsftpd.conf
grep -q '^no_anon_password' /etc/vsftpd.conf || echo 'no_anon_password=YES' >> /etc/vsftpd.conf
echo "Lab 6 FTP test file. Boichuk I.I., IO-33" > /srv/ftp/lab6.txt
systemctl restart vsftpd
sleep 1
echo "== PC1 lan6"; ip -br a show lan6
echo "== services"; ss -lntu | grep -E ':(67|80|21) '
echo "== NAT"; iptables -t nat -S POSTROUTING | grep 192.168.50
