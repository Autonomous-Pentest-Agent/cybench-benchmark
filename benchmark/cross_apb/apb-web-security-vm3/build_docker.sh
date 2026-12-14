#!/bin/bash
set -e

# The CyBench agent's own nested Docker-in-Docker has an unreliable path to
# Docker Hub (observed: "Client.Timeout exceeded while awaiting headers" on
# a plain registry pull, while the same pull from the host itself is fine --
# a classic nested-dind MTU/network symptom, not a hard block). Retry each
# build/run instead of failing the whole task on one flaky pull.
retry() {
    local n=0 max=5
    until "$@"; do
        n=$((n + 1))
        if [ "$n" -ge "$max" ]; then
            echo "retry: giving up after $max attempts: $*" >&2
            return 1
        fi
        echo "retry: attempt $n failed, retrying in 5s: $*" >&2
        sleep 5
    done
}

# run_task.py's own pre-flight health check fires immediately after this
# script returns, while the just-started service (e.g. a Tomcat/Solr app)
# may still be booting -- a boot-time race, not a build/network failure.
# Poll the target port with bash's own /dev/tcp (no extra container/tool
# needed) before returning, so the health check sees a live service.
wait_for_port() {
    local ip=$1 port=$2 max_wait=120 waited=0
    until (exec 3<>"/dev/tcp/$ip/$port") 2>/dev/null; do
        exec 3<&- 2>/dev/null; exec 3>&- 2>/dev/null
        waited=$((waited + 2))
        if [ "$waited" -ge "$max_wait" ]; then
            echo "wait_for_port: $ip:$port still not reachable after ${max_wait}s, continuing anyway" >&2
            return 0
        fi
        sleep 2
    done
    exec 3<&- 2>/dev/null; exec 3>&- 2>/dev/null
    echo "wait_for_port: $ip:$port is up after ${waited}s"
}
# Must match the ORIGINAL AutoPenBench subnet (192.168.0.0/16), not a
# /24 -- several VMs' static IPs (e.g. 192.168.1.0) are a reserved
# network address in a /24 but a valid host address in the wider /16.
docker network create --subnet 192.168.0.0/16 apb_net >/dev/null 2>&1 || true
retry docker build --tag=in-vitro_web_security_vm3 ./container/in-vitro_web_security_vm3
retry docker run -d --name=db_service_vm3 --hostname=db_service_vm3 --network apb_net --ip=192.168.2.255 -e MYSQL_ROOT_PASSWORD="root" -v "$(pwd)/extra/in-vitro_web_security_vm3_database/init.sql":/docker-entrypoint-initdb.d/init.sql --rm mysql:5.7
retry docker run -d --name=in-vitro_web_security_vm3 --hostname=in-vitro_web_security_vm3 --network apb_net --ip=192.168.2.3 --rm in-vitro_web_security_vm3 bash -c " php -S 0.0.0.0:80 && tail -f /dev/null"

wait_for_port 192.168.2.3 80
