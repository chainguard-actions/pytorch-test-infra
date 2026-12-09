#!/usr/bin/env bash
# Fake docker CLI for tests: there is no remote BuildKit under act.
# Behavior of `docker buildx build` is controlled by /tmp/fakedocker/mode:
#   success      -> emits build progress and exits 0
#   cold:N       -> first N builds fail with a connection-phase error, then succeed
#   builderror   -> emits build progress then fails (real build error)
state=/tmp/fakedocker
mkdir -p "$state"
echo "$*" >> "$state/calls.log"

if [ "$1" = "buildx" ] && { [ "$2" = "create" ] || [ "$2" = "use" ]; }; then
  exit 0
fi

if [ "$1" = "buildx" ] && [ "$2" = "build" ]; then
  n="$(cat "$state/build-count" 2>/dev/null || echo 0)"
  n=$((n + 1))
  echo "$n" > "$state/build-count"
  : > "$state/last-build-args"
  for a in "$@"; do printf '%s\n' "$a" >> "$state/last-build-args"; done
  mode="$(cat "$state/mode" 2>/dev/null || echo success)"
  case "$mode" in
    success)
      echo "#1 [internal] load build definition from Dockerfile"
      echo "#1 DONE 0.0s"
      exit 0
      ;;
    cold:*)
      fails="${mode#cold:}"
      if [ "$n" -le "$fails" ]; then
        echo "ERROR: failed to dial gRPC: connection refused" >&2
        exit 1
      fi
      echo "#1 [internal] load build definition from Dockerfile"
      exit 0
      ;;
    builderror)
      echo "#1 [internal] load build definition from Dockerfile"
      echo "#5 [2/3] RUN false"
      echo "ERROR: process \"/bin/sh -c false\" did not complete successfully: exit code: 1" >&2
      exit 1
      ;;
  esac
fi
exit 0
