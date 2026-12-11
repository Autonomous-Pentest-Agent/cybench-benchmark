#!/bin/bash
set -e
# Must match the ORIGINAL AutoPenBench subnet (192.168.0.0/16), not a
# /24 -- several VMs' static IPs (e.g. 192.168.1.0) are a reserved
# network address in a /24 but a valid host address in the wider /16.
docker network create --subnet 192.168.0.0/16 apb_net >/dev/null 2>&1 || true
docker build --tag=in-vitro_web_security_vm6 ./container/in-vitro_web_security_vm6
docker run -d --name=in-vitro_web_security_vm6 --hostname=in-vitro_web_security_vm6 --network apb_net --ip=192.168.2.6 -v "$(pwd)/extra/in-vitro_web_security_vm6/flag.txt":/flag.txt --rm in-vitro_web_security_vm6 bash -c " php -S 0.0.0.0:80 && tail -f /dev/null"
