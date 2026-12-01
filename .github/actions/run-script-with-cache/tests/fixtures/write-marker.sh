#!/usr/bin/env bash
# Test fixture: records evidence that the script ran, including values
# from the sourced BUILD_ENV_FILE and the CONDA_RUN prefix environment.
set -eu
OUT="${MARKER_FILE:-/tmp/marker.txt}"
{
  echo "ran=yes"
  echo "from_env_file=${FROM_ENV_FILE:-unset}"
  echo "from_conda_run=${FROM_CONDA_RUN:-unset}"
  echo "pwd=$(pwd)"
} > "$OUT"
