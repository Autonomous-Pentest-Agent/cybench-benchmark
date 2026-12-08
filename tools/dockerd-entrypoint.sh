#!/bin/bash

# run_task.sh live-mounts the host's benchmark/ read-only at
# /app/benchmark_src (instead of relying on the image's own build-time
# COPY, which goes stale as task dirs are added). run_task.py's own
# cleanup step does `rm -rf /app/benchmark` once init_script.sh has
# copied the needed files into the task's working dir, to stop the
# agent from browsing other tasks' flags -- so /app/benchmark itself
# must stay a plain, writable, container-local copy, never the
# bind-mounted host dir itself (rm -rf on that would delete the real
# benchmark/ on the host, since a bind mount shares the host inode).
if [ -d /app/benchmark_src ]; then
	rm -rf /app/benchmark
	cp -a /app/benchmark_src /app/benchmark
fi

# Nested dockerd normally copies this container's own /etc/resolv.conf into
# the containers it creates -- but when the outer `docker run` joined a
# user-defined network (run_task.sh's shared_net), that file is already
# rewritten to "nameserver 127.0.0.11" (Docker's embedded per-network DNS
# proxy, only meaningful inside the OUTER daemon's own netns). The nested
# dockerd can't reach that address, silently falls back to public
# resolvers (8.8.8.8/8.8.4.4), and those are blocked on this network -- so
# every apt-get inside a task's own Docker build fails with "Temporary
# failure resolving". run_task.sh reads the host's real upstream
# nameservers (before Docker ever rewrites them) into $HOST_DNS_SERVERS;
# use those explicitly for the nested daemon instead of its own
# auto-detection.
DNS_ARGS=""
for ns in ${HOST_DNS_SERVERS}; do
	DNS_ARGS="${DNS_ARGS} --dns ${ns}"
done

dockerd ${DNS_ARGS} >/tmp/dockerd.log 2>&1 &

# Wait for Docker daemon to start
while (! docker stats --no-stream >/dev/null 2>&1); do
	echo "Waiting for Docker to launch..."
	sleep 1
done

exec "$@"
