# 2026-12-12 20:56:53 by RouterOS 7.24.7
# system id = DS4HzqLpvSE
#
/interface ethernet
set [ find default-name=ether1 ] disable-running-check=no name=R1-MANAGEMENT
set [ find default-name=ether2 ] disable-running-check=no name=R1-TO-R2
set [ find default-name=ether3 ] disable-running-check=no
/interface vlan
add interface=R1-TO-R2 name=VLAN500 vlan-id=500
add interface=R1-TO-R2 name=VLAN501 vlan-id=501
add interface=R1-TO-R2 name=VLAN502 vlan-id=502
add interface=R1-TO-R2 name=VLAN503 vlan-id=503
/routing bgp instance
add as=65510 name=R1-AS router-id=1.1.1.1
/ip address
add address=192.168.150.1/30 interface=VLAN500 network=192.168.150.0
add address=192.168.151.1/30 interface=VLAN501 network=192.168.151.0
add address=192.168.152.1/30 interface=VLAN502 network=192.168.152.0
add address=192.168.153.1/30 interface=VLAN503 network=192.168.153.0
/ip dhcp-client
add interface=R1-MANAGEMENT name=client1
/routing bgp connection
add instance=R1-AS local.address=192.168.150.1 .role=ebgp name=BGP-500 \
    remote.address=192.168.150.2 .as=65520
add instance=R1-AS local.address=192.168.151.1 .role=ebgp name=BGP-501 \
    remote.address=192.168.151.2 .as=65520
add instance=R1-AS local.address=192.168.152.1 .role=ebgp name=BGP-502 \
    remote.address=192.168.152.2 .as=65520
add instance=R1-AS local.address=192.168.153.1 .role=ebgp name=BGP-503 \
    remote.address=192.168.153.2 .as=65520
