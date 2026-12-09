#!/usr/bin/env bash
# Start the local OIDC/relay mock and export the OIDC env vars for later steps.
# Usage: bash tests/fixtures/start_mock.sh [STATUS_CODE] [RESPONSE_BODY_FILE]
set -euo pipefail
PORT="${MOCK_PORT:-8765}"
CODE="${1:-200}"
BODY_FILE="${2:-}"
DIR="$(cd "$(dirname "$0")" && pwd)"

rm -rf /tmp/mock
mkdir -p /tmp/mock/requests

if command -v setsid >/dev/null 2>&1; then
  setsid nohup python3 "$DIR/mock_server.py" "$PORT" "$CODE" "$BODY_FILE" \
    > /tmp/mock/server.log 2>&1 < /dev/null &
else
  nohup python3 "$DIR/mock_server.py" "$PORT" "$CODE" "$BODY_FILE" \
    > /tmp/mock/server.log 2>&1 < /dev/null &
fi

for _ in $(seq 1 100); do
  if curl --noproxy '*' -s -o /dev/null "http://127.0.0.1:$PORT/health"; then
    break
  fi
  sleep 0.2
done
if ! curl --noproxy '*' -sf "http://127.0.0.1:$PORT/health"; then
  echo "FAIL: mock server did not start"
  cat /tmp/mock/server.log || true
  exit 1
fi
echo
echo "mock server listening on $PORT (code=$CODE body=$BODY_FILE)"

{
  echo "ACTIONS_ID_TOKEN_REQUEST_URL=http://127.0.0.1:$PORT/token?api-version=2.0"
  echo "ACTIONS_ID_TOKEN_REQUEST_TOKEN=mock-request-token"
  echo "NO_PROXY=127.0.0.1,localhost"
  echo "no_proxy=127.0.0.1,localhost"
} >> "$GITHUB_ENV"
