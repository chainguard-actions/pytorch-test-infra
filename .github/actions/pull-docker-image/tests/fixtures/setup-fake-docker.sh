#!/usr/bin/env bash
# Installs fake `aws` and `docker` binaries on PATH so the action can be tested
# deterministically without AWS credentials or a Docker daemon.
# Behaviour is controlled by marker files in /tmp/fake-docker:
#   image-present  -> `docker inspect --type=image` succeeds
#   pull-fail      -> `docker pull` fails
#   aws-fail       -> `aws ecr get-login-password` fails
# All calls are logged to /tmp/fake-docker/calls.log
set -euo pipefail

FAKE_DIR=/tmp/fake-docker
BIN_DIR="$FAKE_DIR/bin"
rm -rf "$FAKE_DIR"
mkdir -p "$BIN_DIR"
: > "$FAKE_DIR/calls.log"

cat > "$BIN_DIR/aws" <<'EOF'
#!/usr/bin/env bash
echo "aws $*" >> /tmp/fake-docker/calls.log
if [ -f /tmp/fake-docker/aws-fail ]; then
  echo "fake aws failure" >&2
  exit 255
fi
if [ "$1" = "ecr" ] && [ "$2" = "get-login-password" ]; then
  echo "fake-ecr-password"
  exit 0
fi
exit 0
EOF

cat > "$BIN_DIR/docker" <<'EOF'
#!/usr/bin/env bash
LOG=/tmp/fake-docker/calls.log
case "$1" in
  login)
    pw="$(cat)"
    shift
    echo "docker login $* password=$pw" >> "$LOG"
    [ -n "$pw" ] || exit 1
    exit 0
    ;;
  manifest)
    echo "docker manifest $2 $3" >> "$LOG"
    echo '{"layers":[{"size":1048576},{"size":1048576}],"config":{"size":1048576}}'
    exit 0
    ;;
  inspect)
    echo "docker $*" >> "$LOG"
    if [ -f /tmp/fake-docker/image-present ]; then
      echo '[{}]'
      exit 0
    fi
    echo "Error: No such image" >&2
    exit 1
    ;;
  pull)
    echo "docker pull $2" >> "$LOG"
    if [ -f /tmp/fake-docker/pull-fail ]; then
      echo "fake pull failure" >&2
      exit 1
    fi
    exit 0
    ;;
  *)
    echo "docker $*" >> "$LOG"
    exit 0
    ;;
esac
EOF

chmod +x "$BIN_DIR/aws" "$BIN_DIR/docker"
echo "$BIN_DIR" >> "$GITHUB_PATH"
