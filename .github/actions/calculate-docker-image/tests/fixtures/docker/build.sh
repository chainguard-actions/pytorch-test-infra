#!/bin/bash
# Fake docker build script used by the tests: records its arguments instead of building.
echo "$@" > /tmp/fake-build-args.txt
echo "fake build: $*"
