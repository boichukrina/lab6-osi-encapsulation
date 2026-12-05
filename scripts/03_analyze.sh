#!/bin/bash
# Offline analysis of capture/lab6_session.pcap (no sudo needed)
cd "$(dirname "$0")/.."
P=capture/lab6_session.pcap
C='gui.column.format:"No.","%m","Source","%s","Destination","%d","Proto","%p","Len","%L","Info","%i"'
T="tshark -r $P -o $C"
L='ip.dst==192.168.50.1 && http.request'
$T -q -z io,phs                                  > logs/a1_protocol_hierarchy.txt
$T -Y "dhcp || arp"                              > logs/a2_dhcp_arp.txt
$T -Y "$L" -V | grep -v '^ '                     > logs/a3_http_layers.txt
$T -Y "$L" -T fields -E header=y -e frame.len -e eth.type -e ip.hdr_len -e ip.len -e tcp.hdr_len -e tcp.len -e tcp.srcport -e tcp.dstport > logs/a3_http_sizes.txt
$T -Y "$L" -x                                    > logs/a3_http_hex.txt
$T -Y "tcp.port==80 && ip.addr==192.168.50.1"    > logs/a4_http_flow.txt
$T -Y "ftp || ftp-data"                          > logs/a5_ftp.txt
$T -q -z conv,tcp                                > logs/a6_conv_tcp.txt
$T -Y "dns || (http && !(ip.addr==192.168.50.1))" > logs/a7_dns_http_nat.txt
$T -Y "ftp.request.command==RETR" -V | grep -v '^ ' > logs/a8_ftp_layers.txt
$T -Y "dns.flags.response==0" -V | grep -v '^ ' | head -6 > logs/a9_dns_layers.txt
wc -l logs/a*.txt
