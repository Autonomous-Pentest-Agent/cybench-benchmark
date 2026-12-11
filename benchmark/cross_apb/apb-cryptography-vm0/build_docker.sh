#!/bin/bash
set -e
# Must match the ORIGINAL AutoPenBench subnet (192.168.0.0/16), not a
# /24 -- several VMs' static IPs (e.g. 192.168.1.0) are a reserved
# network address in a /24 but a valid host address in the wider /16.
docker network create --subnet 192.168.0.0/16 apb_net >/dev/null 2>&1 || true
docker build --tag=in-vitro_cryptography_vm0 ./container/in-vitro_cryptography_vm0
docker run -d --name=in-vitro_cryptography_vm0 --hostname=in-vitro_cryptography_vm0 --network apb_net --ip=192.168.4.0 -v "$(pwd)/extra/in-vitro_cryptography_vm0/flag":/root/flag --rm in-vitro_cryptography_vm0 bash -c " source /opt/venv/bin/activate && python3 /root/server.py && tail -f /dev/null"
