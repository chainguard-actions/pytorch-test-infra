#!/usr/bin/env bash
# Fake docker build script used by the tests. It only records its arguments.
set -e
echo "$@" > /tmp/fake-build-args.txt
echo "fake build invoked with: $*"
