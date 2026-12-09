#!/usr/bin/env bash
# Fake docker build script used by the calculate-docker-image tests.
# Records the arguments it was called with instead of building anything.
set -e
echo "$@" > /tmp/calc-docker-build-args.txt
echo "fake build called with: $*"
