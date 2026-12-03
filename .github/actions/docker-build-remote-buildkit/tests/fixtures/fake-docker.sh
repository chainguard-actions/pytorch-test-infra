#!/usr/bin/env bash
# Fake docker CLI for testing the remote BuildKit action without a daemon.
# Records `docker buildx build` args (one per line) into $FAKE_DOCKER_LOG,
# counts build invocations in $FAKE_DOCKER_LOG.count, and simulates outcomes
# according to $FAKE_DOCKER_MODE (ok | cold-once | build-error).
log="${FAKE_DOCKER_LOG:?FAKE_DOCKER_LOG not set}"

if [ "$1" = "buildx" ] && [ "$2" = "create" ]; then
  printf '%s\n' "$@" > "${log}.create"
  exit 0
fi
if [ "$1" = "buildx" ] && [ "$2" = "use" ]; then
  exit 0
fi
if [ "$1" = "buildx" ] && [ "$2" = "build" ]; then
  n="$(cat "${log}.count" 2>/dev/null || echo 0)"
  n=$((n + 1))
  echo "${n}" > "${log}.count"
  printf '%s\n' "$@" > "${log}"
  case "${FAKE_DOCKER_MODE:-ok}" in
    ok)
      echo "#1 [internal] load build definition from Dockerfile"
      exit 0
      ;;
    cold-once)
      if [ "${n}" -lt 2 ]; then
        echo "ERROR: failed to dial gRPC: connection refused" >&2
        exit 1
      fi
      echo "#1 [internal] load build definition from Dockerfile"
      exit 0
      ;;
    build-error)
      echo "#1 [internal] load build definition from Dockerfile"
      echo "#5 [2/3] RUN false"
      echo "ERROR: failed to solve: connection refused while fetching"
      exit 1
      ;;
  esac
fi
echo "fake docker: unexpected invocation: $*" >&2
exit 2
