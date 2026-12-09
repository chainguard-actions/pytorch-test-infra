#!/usr/bin/env bash
# Fake docker CLI for testing the remote BuildKit action without a daemon.
# Records each invocation as one line in /tmp/docker-calls.log, args joined by '|'.
# Behaviour of `docker buildx build` is controlled by FAKE_DOCKER_MODE:
#   success            - prints BuildKit progress and exits 0
#   cold-then-success  - fails with a connection error FAKE_DOCKER_FAIL_TIMES times, then succeeds
#   cold-forever       - always fails with a connection error
#   build-error        - fails after BuildKit started (real build error)
log=/tmp/docker-calls.log
{ printf '|'; printf '%s|' "$@"; echo; } >> "$log"

if [ "${1:-}" = "buildx" ] && { [ "${2:-}" = "create" ] || [ "${2:-}" = "use" ]; }; then
  exit 0
fi

if [ "${1:-}" = "buildx" ] && [ "${2:-}" = "build" ]; then
  counter=/tmp/docker-build-count
  n=0
  [ -f "$counter" ] && n="$(cat "$counter")"
  n=$((n + 1))
  echo "$n" > "$counter"
  mode="${FAKE_DOCKER_MODE:-success}"
  case "$mode" in
    success)
      echo "#1 [internal] load build definition from Dockerfile"
      echo "#2 DONE"
      exit 0
      ;;
    cold-then-success)
      if [ "$n" -le "${FAKE_DOCKER_FAIL_TIMES:-2}" ]; then
        echo "ERROR: failed to dial gRPC: dial tcp: connection refused" >&2
        exit 1
      fi
      echo "#1 [internal] load build definition from Dockerfile"
      exit 0
      ;;
    cold-forever)
      echo "ERROR: failed to dial gRPC: dial tcp: connection refused" >&2
      exit 1
      ;;
    build-error)
      echo "#1 [internal] load build definition from Dockerfile"
      echo "#5 [2/3] RUN false"
      echo "ERROR: failed to solve: process did not complete successfully: connection refused" >&2
      exit 1
      ;;
  esac
fi
exit 0
