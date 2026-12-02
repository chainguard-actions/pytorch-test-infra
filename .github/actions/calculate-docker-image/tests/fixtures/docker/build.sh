#!/usr/bin/env bash
# Fake docker build script used by tests: records its arguments instead of building.
set -e
echo "fake build.sh invoked with: $*"
printf '%s\n' "$@" > /tmp/fake-build-args.txt
