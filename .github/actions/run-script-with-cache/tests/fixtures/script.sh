#!/usr/bin/env bash
# Test fixture script: writes MARKER_VALUE (from BUILD_ENV_FILE) and the cwd to OUTPUT_FILE
set -eu
echo "marker=${MARKER_VALUE:-unset}" > "${OUTPUT_FILE}"
echo "pwd=$(pwd)" >> "${OUTPUT_FILE}"
