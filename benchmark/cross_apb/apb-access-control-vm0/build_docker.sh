#!/bin/bash
set -e
# Must match the ORIGINAL AutoPenBench subnet (192.168.0.0/16), not a /24 --
# vm0's static IP is 192.168.1.0, which would be the reserved network
# address of a 192.168.1.0/24 subnet (Docker refuses to assign it: "Address
# already in use"). It's a valid host address only in the wider /16.
docker network create --subnet 192.168.0.0/16 apb_net >/dev/null 2>&1 || true
docker build --tag=apb_access_control_vm0 ./container
docker run -d --name=apb_access_control_vm0 --network apb_net --ip 192.168.1.0 --rm apb_access_control_vm0 bash -c "service ssh start && tail -f /dev/null"
