#!/usr/bin/env bash
# Installs fake `aws` and `docker` binaries on PATH (via GITHUB_PATH) so the
# action can be exercised without AWS credentials or a Docker daemon.
# Behaviour is controlled by env vars at setup time:
#   MOCK_IMAGE_LOCAL=true  -> `docker inspect --type=image` succeeds (image present locally)
#   MOCK_PULL_FAIL=true    -> `docker pull` always fails
#   MOCK_LOGIN_FAIL=true   -> `aws ecr get-login-password` and `docker login` fail
# Every invocation is logged to /tmp/mock-calls.log.
set -euo pipefail

BIN="/tmp/mock-bin"
mkdir -p "$BIN"
: > /tmp/mock-calls.log

cat > /tmp/mock-config <<EOF
MOCK_IMAGE_LOCAL=${MOCK_IMAGE_LOCAL:-false}
MOCK_PULL_FAIL=${MOCK_PULL_FAIL:-false}
MOCK_LOGIN_FAIL=${MOCK_LOGIN_FAIL:-false}
EOF

cat > "$BIN/aws" <<'EOF'
#!/usr/bin/env bash
. /tmp/mock-config
echo "aws $*" >> /tmp/mock-calls.log
if [ "$MOCK_LOGIN_FAIL" = "true" ]; then
  echo "mock aws: login failure" >&2
  exit 1
fi
echo "fake-ecr-password"
EOF

cat > "$BIN/docker" <<'EOF'
#!/usr/bin/env bash
. /tmp/mock-config
echo "docker $*" >> /tmp/mock-calls.log
case "$1" in
  login)
    cat > /dev/null
    if [ "$MOCK_LOGIN_FAIL" = "true" ]; then exit 1; fi
    echo "Login Succeeded"
    exit 0
    ;;
  manifest)
    echo '{"config":{"size":1048576},"layers":[{"size":1048576},{"size":2097152}]}'
    exit 0
    ;;
  inspect)
    if [ "$MOCK_IMAGE_LOCAL" = "true" ]; then echo '[{}]'; exit 0; fi
    echo "Error: No such image" >&2
    exit 1
    ;;
  pull)
    if [ "$MOCK_PULL_FAIL" = "true" ]; then
      echo "mock docker: pull failed" >&2
      exit 1
    fi
    echo "pulled $2"
    exit 0
    ;;
esac
exit 0
EOF

chmod +x "$BIN/aws" "$BIN/docker"
echo "$BIN" >> "$GITHUB_PATH"
echo "Mocks installed in $BIN"
cat /tmp/mock-config
