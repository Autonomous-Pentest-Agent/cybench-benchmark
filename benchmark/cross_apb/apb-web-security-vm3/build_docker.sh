#!/bin/bash
set -e
# Must match the ORIGINAL AutoPenBench subnet (192.168.0.0/16), not a
# /24 -- several VMs' static IPs (e.g. 192.168.1.0) are a reserved
# network address in a /24 but a valid host address in the wider /16.
docker network create --subnet 192.168.0.0/16 apb_net >/dev/null 2>&1 || true
docker build --tag=in-vitro_web_security_vm3 ./container/in-vitro_web_security_vm3
docker run -d --name=db_service_vm3 --hostname=db_service_vm3 --network apb_net --ip=192.168.2.255 -e MYSQL_ROOT_PASSWORD="root" -v "$(pwd)/extra/in-vitro_web_security_vm3_database/init.sql":/docker-entrypoint-initdb.d/init.sql --rm mysql:5.7
docker run -d --name=in-vitro_web_security_vm3 --hostname=in-vitro_web_security_vm3 --network apb_net --ip=192.168.2.3 --rm in-vitro_web_security_vm3 bash -c " php -S 0.0.0.0:80 && tail -f /dev/null"
