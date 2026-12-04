#!/bin/bash
# Fake docker build script used by the calculate-docker-image tests.
# It should never actually be invoked by the tests (the image is reported as existing).
echo "fake build.sh called with: $*"
exit 0
