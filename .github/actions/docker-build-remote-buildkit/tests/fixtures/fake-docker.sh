#!/usr/bin/env bash
# Fake `docker` CLI for testing the remote BuildKit action under act.
# State lives in /tmp/fake-docker:
#   mode        - success | coldstart | builderror | coldforever
#   fail_until  - (coldstart) number of build invocations that fail with a dial error
#   count       - number of non-setup invocations so far
#   args-N      - args of invocation N, one per line
#   line-N      - args of invocation N, space-joined
#   setup.log   - buildx create/use invocations
state=/tmp/fake-docker
mkdir -p "$state"

if [ "${1:-}" = "buildx" ] && { [ "${2:-}" = "create" ] || [ "${2:-}" = "use" ]; }; then
  echo "$*" >> "$state/setup.log"
  exit 0
fi

n=$(cat "$state/count" 2>/dev/null || echo 0)
n=$((n + 1))
echo "$n" > "$state/count"
printf '%s\n' "$@" > "$state/args-$n"
echo "$*" > "$state/line-$n"

mode=$(cat "$state/mode" 2>/dev/null || echo success)
case "$mode" in
  success)
    echo "#1 [internal] load build definition from Dockerfile"
    echo "#9 DONE"
    exit 0
    ;;
  coldstart)
    fail_until=$(cat "$state/fail_until" 2>/dev/null || echo 0)
    if [ "$n" -le "$fail_until" ]; then
      echo "ERROR: failed to dial gRPC: connection refused"
      exit 1
    fi
    echo "#1 [internal] load build definition from Dockerfile"
    exit 0
    ;;
  builderror)
    echo "#1 [internal] load build definition from Dockerfile"
    echo "#5 [2/3] RUN false"
    echo "ERROR: process \"/bin/sh -c false\" did not complete successfully: exit code: 1"
    exit 1
    ;;
  coldforever)
    echo "ERROR: failed to dial gRPC: connection refused"
    exit 1
    ;;
esac
exit 0
