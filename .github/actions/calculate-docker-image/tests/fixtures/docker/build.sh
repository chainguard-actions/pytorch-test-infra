#!/bin/bash
# Fake docker build script used by the calculate-docker-image tests.
# Records its arguments instead of building a real image.
set -e
echo "$@" > /tmp/calc-docker-build-args.txt
echo "fake build invoked with: $*"
