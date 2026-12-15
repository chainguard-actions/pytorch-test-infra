#!/usr/bin/env bash
set -euo pipefail
echo "script ran from $(pwd)"
echo "ENV_FROM_BUILD_FILE=${ENV_FROM_BUILD_FILE:-unset}"
echo "CONDA_PREFIX_VAR=${CONDA_PREFIX_VAR:-unset}"
{
  echo "ran=yes"
  echo "pwd=$(pwd)"
  echo "build_env=${ENV_FROM_BUILD_FILE:-unset}"
  echo "conda_var=${CONDA_PREFIX_VAR:-unset}"
} > "${MARKER_FILE}"
