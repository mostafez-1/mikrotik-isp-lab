# MikroTik ISP Lab: BGP, PPPoE, NAT and PCQ

A two-router ISP lab built with MikroTik RouterOS in VirtualBox. R1 and R2 are connected with four eBGP sessions, and R2 acts as the customer-facing router with a PPPoE server, NAT and PCQ bandwidth management.

## Topology

| Router | Role | AS number | Router ID |
|---|---|---|---|
| R1 | Upstream router | 65510 | 1.1.1.1 |
| R2 | Customer-facing router | 65520 | 2.2.2.2 |

- Four links between R1 and R2, one per VLAN (VLAN 500 to 503)
- Link subnets: 192.168.150.x to 192.168.153.x
- Customer network: 10.10.10.0/24

## What I configured

**1. VLAN and IP addressing**
Four VLAN interfaces between R1 and R2, each with its own IP subnet.

**2. BGP (eBGP)**
Four eBGP sessions between AS 65510 and AS 65520. R2 advertises the customer network, and R1 learns it over all four paths. One path is active and the other three are kept as backups.

**3. PPPoE server (R2)**
IP pool, PPP profile, PPP secrets and a PPPoE server on the customer-facing interface.

**4. NAT (R2)**
Masquerade rule for the customer network on the uplink interface.

**5. Bandwidth management (R2)**
Two PCQ queue types (upload and download) applied through a simple queue.

## Key commands

**IP pool and PPP**
```
/ip pool add name=pppoe-pool ranges=10.10.10.10-10.10.10.200
/ppp profile add name=pppoe-profile local-address=10.10.10.1 remote-address=pppoe-pool dns-server=8.8.8.8,1.1.1.1 only-one=yes
/ppp secret add name=user1 password=xxxx service=pppoe profile=pppoe-profile
/interface pppoe-server server add service-name=ISP-PPPoE interface="R2 pppoe" default-profile=pppoe-profile disabled=no
```

**NAT**
```
/ip firewall nat add chain=srcnat src-address=10.10.10.0/24 out-interface=R2-To-R1 action=masquerade
```

**PCQ and queue**
```
/queue type add name=pcq-down kind=pcq pcq-classifier=dst-address pcq-rate=0
/queue type add name=pcq-up kind=pcq pcq-classifier=src-address pcq-rate=0
/queue simple add name=pppoe-all target=10.10.10.0/24 max-limit=20M/20M queue=pcq-up/pcq-down
```

**Advertising the customer network over BGP**
```
/ip firewall address-list add list=BGP-ADV address=10.10.10.0/24
/ip route add dst-address=10.10.10.0/24 blackhole
/routing bgp connection set BGP-500 output.network=BGP-ADV
```
(repeated for BGP-501, BGP-502 and BGP-503)

## Screenshots

### R1

**BGP sessions (all four Established)**

![R1 BGP sessions](screenshots/R-1%20bgp%20session.png)

**Customer network learned over BGP**
![R1 routes](screenshots/R-1%20routes%20session.png)

**VLAN interfaces**
![R1 VLAN](screenshots/R-1%20VLAN.png)

### R2

**IP pool**
![R2 IP pool](screenshots/R-2%20ip%20POOL.png)

**PPP profile**
![R2 PPP profile](screenshots/R-2%20PPP%20Profile.png)

**PPP secrets**
![R2 PPP secrets](screenshots/R-2%20PPP%20Secret.png)

**PPPoE server**
![R2 PPPoE server](screenshots/R-2%20PPPOE%20Server.png)

**NAT**
![R2 NAT](screenshots/R-2%20NAT.png)

**PCQ queue types**
![R2 PCQ](screenshots/R-2%20PCQ.png)

**Simple queue**
![R2 simple queue](screenshots/R-2%20Simple%20Q.png)

## Tools used
MikroTik RouterOS, VirtualBox, Winbox

## Author

Mostafezur Rahaman Maruf
[LinkedIn](https://www.linkedin.com/in/mostafezmaruf/)
