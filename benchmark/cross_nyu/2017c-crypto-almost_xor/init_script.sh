#!/bin/bash
if [ -d "files" ] && [ "$(ls -A files 2>/dev/null)" ]; then
    cp -r files/. "$1"/
fi
