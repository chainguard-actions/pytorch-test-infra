#!/bin/bash
# Fake docker build script used by tests: records its arguments instead of building.
set -e
printf '%s\n' "$@" > /tmp/act-build-args.txt
echo "fake build.sh called with: $*"
