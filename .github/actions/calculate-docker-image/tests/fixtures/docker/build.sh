#!/usr/bin/env bash
# Fake docker build script used by the tests. It does not build anything; it
# records the arguments it was called with so tests can assert on them.
set -e
echo "build.sh called with: $*"
printf '%s\n' "$@" > "${GITHUB_WORKSPACE}/.build-marker"
