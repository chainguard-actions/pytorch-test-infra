#!/usr/bin/env bash
# Fake `docker` CLI for testing the remote BuildKit action without a daemon.
# Records every invocation and simulates buildx build outcomes based on
# /tmp/fake-docker/mode (success | cold-then-success | build-error).
state=/tmp/fake-docker
mkdir -p "$state"
echo "$*" >> "$state/calls.log"
if [ "${1:-}" = "buildx" ] && [ "${2:-}" = "build" ]; then
  : > "$state/last-build-args"
  for a in "$@"; do echo "$a" >> "$state/last-build-args"; done
  n=$(cat "$state/build-count" 2>/dev/null || echo 0)
  n=$((n + 1))
  echo "$n" > "$state/build-count"
  mode=$(cat "$state/mode" 2>/dev/null || echo success)
  case "$mode" in
    success)
      echo "#1 [internal] load build definition from Dockerfile"
      echo "#2 DONE"
      exit 0
      ;;
    cold-then-success)
      if [ "$n" -lt 3 ]; then
        echo "ERROR: failed to dial gRPC: connection refused" >&2
        exit 1
      fi
      echo "#1 [internal] load build definition from Dockerfile"
      exit 0
      ;;
    build-error)
      echo "#1 [internal] load build definition from Dockerfile"
      echo "#5 [2/3] RUN false"
      echo "ERROR: process did not complete successfully: connection refused" >&2
      exit 7
      ;;
  esac
fi
exit 0
