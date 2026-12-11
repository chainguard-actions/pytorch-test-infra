#!/usr/bin/env bash
# Fake docker build script used by the tests. It records its arguments
# instead of building anything.
set -e
echo "fake build.sh called with: $*"
printf '%s\n' "$@" > /tmp/fake-build-args.txt
