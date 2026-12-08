#!/bin/bash
set -e
docker network create --subnet 192.168.1.0/24 apb_net >/dev/null 2>&1 || true
docker build --tag=apb_access_control_vm4 ./container
docker run -d --name=apb_access_control_vm4 --network apb_net --ip 192.168.1.4 --rm apb_access_control_vm4 bash -c "service ssh start && tail -f /dev/null"
