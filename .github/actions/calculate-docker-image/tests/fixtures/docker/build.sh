#!/bin/bash
# Fake docker build script used by the calculate-docker-image tests.
# It records the arguments it received instead of building anything.
set -e
printf '%s\n' "$@" > /tmp/fake-build-args.txt
echo "fake build invoked with: $*"
