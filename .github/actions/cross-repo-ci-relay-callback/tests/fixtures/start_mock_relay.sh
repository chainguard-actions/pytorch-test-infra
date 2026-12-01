#!/usr/bin/env bash
# Start the local OIDC/relay stand-in and export its coordinates.
set -euo pipefail
OUT=/tmp/relay-mock
rm -rf "$OUT"
mkdir -p "$OUT"
nohup python3 "$GITHUB_WORKSPACE/tests/fixtures/mock_relay.py" "$OUT" > /tmp/relay-mock.log 2>&1 < /dev/null &
for _ in $(seq 1 100); do
  [ -s "$OUT/port" ] && break
  sleep 0.1
done
if [ ! -s "$OUT/port" ]; then
  echo "FAIL: mock relay did not start"
  cat /tmp/relay-mock.log || true
  exit 1
fi
PORT="$(cat "$OUT/port")"
curl -sf "http://127.0.0.1:$PORT/health"
echo
echo "mock relay listening on port $PORT"
{
  echo "RELAY_PORT=$PORT"
  echo "RELAY_DIR=$OUT"
  echo "ACTIONS_ID_TOKEN_REQUEST_URL=http://127.0.0.1:$PORT/token?api-version=2.0"
  echo "ACTIONS_ID_TOKEN_REQUEST_TOKEN=mock-request-token"
} >> "$GITHUB_ENV"
