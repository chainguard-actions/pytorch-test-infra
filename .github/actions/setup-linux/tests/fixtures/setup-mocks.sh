#!/usr/bin/env bash
# Install fake curl/aws/docker/sudo/systemctl/lspci on PATH so the action can be
# exercised under act without EC2 metadata, AWS credentials or a real docker daemon.
set -euo pipefail

MOCKBIN="${RUNNER_TEMP}/mockbin"
MOCK_LOG="${RUNNER_TEMP}/mock-calls.log"
rm -rf "$MOCKBIN"
mkdir -p "$MOCKBIN"
: > "$MOCK_LOG"

REAL_CURL="$(command -v curl || echo /usr/bin/curl)"

cat > "$MOCKBIN/curl" <<EOF
#!/usr/bin/env bash
# Fail fast for EC2 metadata endpoint, otherwise use real curl.
case "\$*" in
  *169.254.169.254*)
    echo "curl \$*" >> "$MOCK_LOG"
    case "\$*" in
      *api/token*) echo "fake-token"; exit 0 ;;
      *ami-id*) echo "ami-0123456789abcdef0"; exit 0 ;;
      *instance-id*) echo "i-0123456789abcdef0"; exit 0 ;;
      *instance-type*) echo "c5.large"; exit 0 ;;
    esac
    exit 22 ;;
esac
exec "$REAL_CURL" "\$@"
EOF

cat > "$MOCKBIN/aws" <<EOF
#!/usr/bin/env bash
echo "aws \$*" >> "$MOCK_LOG"
case "\$1 \$2" in
  "sts get-caller-identity")
    printf '{\n    "UserId": "AIDAEXAMPLE",\n    "Account": "123456789012",\n    "Arn": "arn:aws:iam::123456789012:user/test"\n}\n'
    ;;
  "ecr get-login-password")
    echo "fake-ecr-password"
    ;;
esac
exit 0
EOF

cat > "$MOCKBIN/docker" <<EOF
#!/usr/bin/env bash
if [ "\${1:-}" = "login" ]; then
  pw="\$(cat)"
  echo "docker \$* (password=\$pw)" >> "$MOCK_LOG"
  echo "Login Succeeded"
  exit 0
fi
echo "docker \$*" >> "$MOCK_LOG"
exit 0
EOF

cat > "$MOCKBIN/sudo" <<EOF
#!/usr/bin/env bash
echo "sudo \$*" >> "$MOCK_LOG"
exec "\$@"
EOF

cat > "$MOCKBIN/systemctl" <<EOF
#!/usr/bin/env bash
echo "systemctl \$*" >> "$MOCK_LOG"
exit 0
EOF

cat > "$MOCKBIN/lspci" <<EOF
#!/usr/bin/env bash
echo "lspci \$*" >> "$MOCK_LOG"
echo "00:00.0 Host bridge: Intel Corporation 440FX"
exit 0
EOF

chmod +x "$MOCKBIN"/*
echo "$MOCKBIN" >> "$GITHUB_PATH"
echo "MOCK_LOG=$MOCK_LOG" >> "$GITHUB_ENV"
echo "Mocks installed in $MOCKBIN"
