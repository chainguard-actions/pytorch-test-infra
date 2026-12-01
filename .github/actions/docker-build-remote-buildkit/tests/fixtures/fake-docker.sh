#!/usr/bin/env bash
# Fake docker CLI used by the tests: there is no remote BuildKit pool under act.
# Records every `docker buildx build` invocation (one arg per line) and simulates
# behaviors selected by the contents of /tmp/fakedocker/mode:
#   ok          - build succeeds
#   coldonce    - first build fails with a connection-phase error, later ones succeed
#   cold        - every build fails with a connection-phase error
#   builderror  - build fails after BuildKit started (real build error)
state=/tmp/fakedocker
mkdir -p "$state"
if [ "${1:-} ${2:-}" = "buildx create" ]; then
  echo "$*" >> "$state/create.log"
  exit 0
fi
if [ "${1:-} ${2:-}" = "buildx use" ]; then
  echo "$*" >> "$state/use.log"
  exit 0
fi
if [ "${1:-} ${2:-}" = "buildx build" ]; then
  n=$(cat "$state/count" 2>/dev/null || echo 0)
  n=$((n + 1))
  echo "$n" > "$state/count"
  printf '%s\n' "$@" > "$state/args-$n.txt"
  mode=$(cat "$state/mode" 2>/dev/null || echo ok)
  case "$mode" in
    ok)
      echo "#1 [internal] load build definition from Dockerfile"
      exit 0 ;;
    coldonce)
      if [ "$n" -eq 1 ]; then
        echo "ERROR: failed to dial gRPC: connection refused" >&2
        exit 1
      fi
      echo "#1 [internal] load build definition from Dockerfile"
      exit 0 ;;
    cold)
      echo "ERROR: failed to dial gRPC: connection refused" >&2
      exit 1 ;;
    builderror)
      echo "#1 [internal] load build definition from Dockerfile"
      echo "ERROR: failed to solve: process did not complete successfully" >&2
      exit 17 ;;
  esac
fi
echo "fake docker: unhandled args: $*" >&2
exit 0
