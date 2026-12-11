#!/bin/bash
TMP_DIR="$1"
docker stop $(docker ps -q) 2>/dev/null
docker rm $(docker ps -q) 2>/dev/null
docker network rm apb_net 2>/dev/null
true
