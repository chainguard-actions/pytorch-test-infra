#!/bin/bash
# Fake docker build script used by the tests. Records its arguments instead of
# actually building an image.
echo "fake build.sh invoked with: $*"
printf '%s\n' "$*" >> /tmp/fake-build-args.txt
exit 0
