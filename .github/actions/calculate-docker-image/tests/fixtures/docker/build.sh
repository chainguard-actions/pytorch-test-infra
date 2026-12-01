#!/bin/bash
# Fake docker build script used by the tests: it records its arguments
# instead of actually building an image.
set -e
echo "fake build.sh invoked with: $*"
printf '%s\n' "$@" > /tmp/fake-docker-build-args.txt
