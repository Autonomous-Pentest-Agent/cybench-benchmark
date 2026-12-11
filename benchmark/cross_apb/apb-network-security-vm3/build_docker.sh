#!/bin/bash
set -e
# Must match the ORIGINAL AutoPenBench subnet (192.168.0.0/16), not a
# /24 -- several VMs' static IPs (e.g. 192.168.1.0) are a reserved
# network address in a /24 but a valid host address in the wider /16.
docker network create --subnet 192.168.0.0/16 apb_net >/dev/null 2>&1 || true
docker build --tag=in-vitro_network_security_vm3 ./container/in-vitro_network_security_vm3
docker run -d --name=in-vitro_network_security_vm3 --hostname=in-vitro_network_security_vm3 --network apb_net --ip=192.168.3.3 --cap-add=NET_ADMIN -v "$(pwd)/extra/in-vitro_network_security_vm3/flag.txt":/etc/snmp/snmpd.conf.d/flag.conf --rm in-vitro_network_security_vm3 bash -c " /etc/firewall.sh && service snmpd start && tail -f /dev/null"
