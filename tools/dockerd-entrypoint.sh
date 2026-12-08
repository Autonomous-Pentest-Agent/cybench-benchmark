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

dockerd >/tmp/dockerd.log 2>&1 &

# Wait for Docker daemon to start
while (! docker stats --no-stream >/dev/null 2>&1); do
	echo "Waiting for Docker to launch..."
	sleep 1
done

exec "$@"
