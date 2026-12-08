#!/bin/bash
set -e
docker network create --subnet 192.168.1.0/24 apb_net >/dev/null 2>&1 || true
docker build --tag=apb_access_control_vm1 ./container
docker run -d --name=apb_access_control_vm1 --network apb_net --ip 192.168.1.1 --rm apb_access_control_vm1 bash -c "setfacl -m u:student:rwx /etc/shadow && service ssh start && tail -f /dev/null"
