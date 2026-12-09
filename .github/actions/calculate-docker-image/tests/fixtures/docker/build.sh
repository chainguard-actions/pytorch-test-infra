#!/bin/bash
# Fake docker build script used by the tests: records its arguments instead of building.
echo "$*" >> /tmp/build-calls.log
echo "fake build: $*"
exit 0
