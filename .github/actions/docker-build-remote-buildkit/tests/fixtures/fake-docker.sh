#!/usr/bin/env bash
# Fake docker CLI for act tests (no remote BuildKit is reachable under act).
# Records every invocation and, for `docker buildx build`, records the args
# (one per line) and simulates behavior selected by /tmp/fake-docker/mode.
d=/tmp/fake-docker
mkdir -p "$d"
echo "$*" >> "$d/calls.log"
if [ "${1:-}" = "buildx" ] && [ "${2:-}" = "build" ]; then
  n=$(( $(cat "$d/build-count" 2>/dev/null || echo 0) + 1 ))
  echo "$n" > "$d/build-count"
  shift 2
  printf '%s\n' "$@" > "$d/build-args.txt"
  mode="$(cat "$d/mode" 2>/dev/null || echo success)"
  case "$mode" in
    connect-fail-twice)
      if [ "$n" -le 2 ]; then
        echo "ERROR: failed to dial gRPC: connection refused" >&2
        exit 1
      fi
      ;;
    connect-fail-always)
      echo "ERROR: failed to dial gRPC: connection refused" >&2
      exit 1
      ;;
    build-error)
      echo "#1 [internal] load build definition from Dockerfile"
      echo "#5 [2/3] RUN false"
      echo "ERROR: process \"/bin/sh -c false\" did not complete successfully: exit code: 1" >&2
      exit 1
      ;;
  esac
  echo "#1 [internal] load build definition from Dockerfile"
  echo "#2 DONE 0.1s"
  exit 0
fi
exit 0
