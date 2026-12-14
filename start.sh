#!/bin/sh
set -eu

# Start the local YouTube PO-token provider on the same outbound IP as Cobalt.
node /opt/bgutil/build/main.js --host 127.0.0.1 --port 4416 &
POT_PID=$!

# Wait until the provider HTTP endpoint is accepting requests before Cobalt
# performs its initial YouTube-session fetch.
attempt=0
until node -e "fetch('http://127.0.0.1:4416/ping').then(r => process.exit(r.ok ? 0 : 1)).catch(() => process.exit(1))"; do
  attempt=$((attempt + 1))
  if [ "$attempt" -ge 30 ]; then
    echo "PO-token provider did not become ready" >&2
    kill "$POT_PID" 2>/dev/null || true
    exit 1
  fi
  sleep 1
done

exec node /app/src/cobalt
