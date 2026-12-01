#!/usr/bin/env bash
# Installs fake curl/aws/docker/sudo/systemctl/lspci binaries on PATH so the
# EC2-oriented "Setup Linux" action can run under act without touching AWS,
# the EC2 metadata endpoint, or the host Docker daemon.
#
# Behaviour knobs (read at mock runtime from files in $MOCK_STATE):
#   docker_down     - if present, "docker version" fails (daemon not running)
#   systemctl_inactive - if present, "systemctl is-active" fails
set -euo pipefail

MOCK_BIN="${RUNNER_TEMP}/mockbin"
MOCK_LOGS="${RUNNER_TEMP}/mock-logs"
MOCK_STATE="${RUNNER_TEMP}/mock-state"
rm -rf "$MOCK_BIN" "$MOCK_LOGS" "$MOCK_STATE"
mkdir -p "$MOCK_BIN" "$MOCK_LOGS" "$MOCK_STATE"

REAL_CURL="$(command -v curl || true)"

cat > "$MOCK_BIN/curl" <<EOF
#!/usr/bin/env bash
echo "\$*" >> "$MOCK_LOGS/curl.log"
case "\$*" in
  *169.254.169.254/latest/api/token*)
    echo "fake-imds-token"; exit 0 ;;
  *169.254.169.254/latest/meta-data/ami-id*)
    echo "ami-0123456789abcdef0"; exit 0 ;;
  *169.254.169.254/latest/meta-data/instance-id*)
    echo "i-0fakeinstance00001"; exit 0 ;;
  *169.254.169.254/latest/meta-data/instance-type*)
    echo "c5.large"; exit 0 ;;
  *169.254.169.254*)
    exit 22 ;;
esac
if [ -n "$REAL_CURL" ]; then exec "$REAL_CURL" "\$@"; fi
exit 1
EOF

cat > "$MOCK_BIN/aws" <<EOF
#!/usr/bin/env bash
echo "\$*" >> "$MOCK_LOGS/aws.log"
case "\$1 \$2" in
  "sts get-caller-identity")
    cat <<'JSON'
{
    "UserId": "AIDAFAKEUSER",
    "Account": "123456789012",
    "Arn": "arn:aws:iam::123456789012:user/fake"
}
JSON
    exit 0 ;;
  "ecr get-login-password")
    echo "fake-ecr-password"; exit 0 ;;
esac
exit 1
EOF

cat > "$MOCK_BIN/docker" <<EOF
#!/usr/bin/env bash
echo "\$*" >> "$MOCK_LOGS/docker.log"
case "\$1" in
  version)
    if [ -f "$MOCK_STATE/docker_down" ]; then exit 1; fi
    echo "Docker version fake"; exit 0 ;;
  login)
    pw="\$(cat)"
    echo "password=\$pw" >> "$MOCK_LOGS/docker-login.log"
    echo "Login Succeeded"; exit 0 ;;
  ps)
    exit 0 ;;
  stop)
    exit 1 ;;
  system)
    echo "Total reclaimed space: 0B"; exit 0 ;;
esac
exit 0
EOF

cat > "$MOCK_BIN/systemctl" <<EOF
#!/usr/bin/env bash
echo "\$*" >> "$MOCK_LOGS/systemctl.log"
case "\$1" in
  is-active)
    if [ -f "$MOCK_STATE/systemctl_inactive" ]; then exit 3; fi
    exit 0 ;;
esac
exit 0
EOF

cat > "$MOCK_BIN/sudo" <<EOF
#!/usr/bin/env bash
echo "\$*" >> "$MOCK_LOGS/sudo.log"
exec "\$@"
EOF

cat > "$MOCK_BIN/lspci" <<EOF
#!/usr/bin/env bash
echo "\$*" >> "$MOCK_LOGS/lspci.log"
echo "00:00.0 Host bridge: Intel Corporation 440FX - 82441FX PMC"
echo "00:03.0 Ethernet controller: Amazon.com, Inc. Elastic Network Adapter"
exit 0
EOF

chmod +x "$MOCK_BIN"/*
echo "$MOCK_BIN" >> "$GITHUB_PATH"
echo "Mocks installed in $MOCK_BIN"
