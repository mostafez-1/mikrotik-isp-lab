# 2026-12-11 20:20:28 by RouterOS 7.24.7
# system id = 5PQwhYxgrlL
#
/interface ethernet
set [ find default-name=ether1 ] disable-running-check=no name=R2-Management
set [ find default-name=ether3 ] disable-running-check=no name=R2-PPPOE
set [ find default-name=ether2 ] disable-running-check=no name=R2-TO-R1
/interface vlan
add interface=R2-TO-R1 name=VLAN500 vlan-id=500
add interface=R2-TO-R1 name=VLAN501 vlan-id=501
add interface=R2-TO-R1 name=VLAN502 vlan-id=502
add interface=R2-TO-R1 name=VLAN503 vlan-id=503
/ip pool
add name=pppoe-pool ranges=192.168.10.10-192.168.10.250
/ppp profile
add dns-server=8.8.8.8,1.1.1.1 local-address=192.168.10.1 name=pppoe-profile \
    only-one=yes remote-address=pppoe-pool
/queue type
add kind=pcq name=pcq-down pcq-classifier=dst-address
add kind=pcq name=pcq-up pcq-classifier=src-address
/queue simple
add max-limit=20M/20M name=pppoe-all queue=pcq-up/pcq-down target=\
    192.168.10.0/24
/routing bgp instance
add as=65520 name=R2-AS router-id=2.2.2.2
/interface pppoe-server server
add default-profile=pppoe-profile disabled=no interface=R2-PPPOE \
    service-name=ISP-PPPOE
/ip address
add address=192.168.150.2/30 interface=VLAN500 network=192.168.150.0
add address=192.168.151.2/30 interface=VLAN501 network=192.168.151.0
add address=192.168.152.2/30 interface=VLAN502 network=192.168.152.0
add address=192.168.153.2/30 interface=VLAN503 network=192.168.153.0
/ip dhcp-client
add interface=R2-Management name=client1
/ip firewall address-list
add address=192.168.10.0/24 list=BGP-ADV
/ip firewall nat
add action=masquerade chain=srcnat out-interface=R2-TO-R1 src-address=\
    192.168.10.0/24
/ip route
add blackhole dst-address=192.168.10.0/24
/ppp secret
add name=user1 profile=pppoe-profile service=pppoe
add name=user2 profile=pppoe-profile service=pppoe
/routing bgp connection
add instance=R2-AS local.address=192.168.150.2 .role=ebgp name=BGP-500 \
    output.network=BGP-ADV remote.address=192.168.150.1 .as=65510
add instance=R2-AS local.address=192.168.151.2 .role=ebgp name=BGP-501 \
    output.network=BGP-ADV remote.address=192.168.151.1 .as=65510
add instance=R2-AS local.address=192.168.152.2 .role=ebgp name=BGP-502 \
    output.network=BGP-ADV remote.address=192.168.152.1 .as=65510
add instance=R2-AS local.address=192.168.153.2 .role=ebgp name=BGP-503 \
    output.network=BGP-ADV remote.address=192.168.153.1 .as=65510
/system identity
set name=R2
