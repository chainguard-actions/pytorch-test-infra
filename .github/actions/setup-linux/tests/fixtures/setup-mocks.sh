#!/usr/bin/env bash
# Install stub binaries (curl for EC2 metadata, aws, docker, lspci, optionally sudo)
# on PATH so the action can run outside of EC2 under act.
set -euo pipefail

MOCKBIN="${RUNNER_TEMP}/mockbin"
MOCKLOG="${RUNNER_TEMP}/mock-calls.log"
mkdir -p "$MOCKBIN"
: > "$MOCKLOG"

REAL_CURL="$(command -v curl || true)"

cat > "$MOCKBIN/curl" <<EOF
#!/usr/bin/env bash
echo "curl \$*" >> "$MOCKLOG"
case "\$*" in
  *169.254.169.254/latest/api/token*) echo "fake-token"; exit 0 ;;
  *169.254.169.254/latest/meta-data/ami-id*) echo "ami-0123456789abcdef0"; exit 0 ;;
  *169.254.169.254/latest/meta-data/instance-id*) echo "i-0123456789abcdef0"; exit 0 ;;
  *169.254.169.254/latest/meta-data/instance-type*) echo "c5.large"; exit 0 ;;
  *169.254.169.254*) exit 22 ;;
esac
if [ -n "$REAL_CURL" ]; then exec "$REAL_CURL" "\$@"; fi
exit 1
EOF

cat > "$MOCKBIN/aws" <<EOF
#!/usr/bin/env bash
echo "aws \$*" >> "$MOCKLOG"
case "\$*" in
  "sts get-caller-identity"*)
    printf '{\n    "UserId": "AIDAEXAMPLE",\n    "Account": "123456789012",\n    "Arn": "arn:aws:iam::123456789012:user/test"\n}\n'
    ;;
  "ecr get-login-password"*)
    echo "fake-ecr-password"
    ;;
  *) exit 1 ;;
esac
EOF

cat > "$MOCKBIN/docker" <<EOF
#!/usr/bin/env bash
case "\$1" in
  login)
    pw="\$(cat)"
    echo "docker \$* password=\$pw" >> "$MOCKLOG"
    echo "Login Succeeded"
    ;;
  ps)
    echo "docker \$*" >> "$MOCKLOG"
    ;;
  *)
    echo "docker \$*" >> "$MOCKLOG"
    ;;
esac
exit 0
EOF

cat > "$MOCKBIN/lspci" <<EOF
#!/usr/bin/env bash
echo "lspci \$*" >> "$MOCKLOG"
echo "00:00.0 Host bridge: Intel Corporation 440FX - 82441FX PMC"
EOF

if ! command -v sudo >/dev/null 2>&1; then
  cat > "$MOCKBIN/sudo" <<'EOF'
#!/usr/bin/env bash
exec "$@"
EOF
fi

chmod +x "$MOCKBIN"/*
echo "$MOCKBIN" >> "$GITHUB_PATH"
echo "MOCKLOG=$MOCKLOG" >> "$GITHUB_ENV"
