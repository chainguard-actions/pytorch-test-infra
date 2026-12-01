#!/usr/bin/env bash
# Installs fake `aws` and `docker` binaries on PATH that log their invocations.
# Behaviour is controlled via env vars read at call time:
#   FAKE_IMAGE_PRESENT=true  -> `docker inspect --type=image` succeeds
#   FAKE_PULL_FAIL=true      -> `docker pull` fails
set -euo pipefail

MOCK_DIR="${RUNNER_TEMP:-/tmp}/fake-bin"
LOG="${RUNNER_TEMP:-/tmp}/fake-calls.log"
mkdir -p "$MOCK_DIR"
: > "$LOG"

cat > "$MOCK_DIR/aws" <<EOF
#!/usr/bin/env bash
echo "aws \$*" >> "$LOG"
echo "fake-password"
EOF

cat > "$MOCK_DIR/docker" <<EOF
#!/usr/bin/env bash
echo "docker \$*" >> "$LOG"
case "\$1" in
  login)
    cat >/dev/null
    echo "Login Succeeded"
    ;;
  manifest)
    echo '{"config":{"size":1048576},"layers":[{"size":1048576},{"size":2097152}]}'
    ;;
  inspect)
    if [ "\${FAKE_IMAGE_PRESENT:-false}" = "true" ]; then
      echo '[{}]'
      exit 0
    fi
    exit 1
    ;;
  pull)
    if [ "\${FAKE_PULL_FAIL:-false}" = "true" ]; then
      echo "pull failed" >&2
      exit 1
    fi
    echo "pulled \$2"
    ;;
esac
exit 0
EOF

chmod +x "$MOCK_DIR/aws" "$MOCK_DIR/docker"
echo "$MOCK_DIR" >> "$GITHUB_PATH"
echo "FAKE_LOG=$LOG" >> "$GITHUB_ENV"
