#!/bin/sh
set -eu

echo "[SKACHK] Starting virtual display for YouTube session generator"
Xvfb :99 -ac -screen 0 1280x720x16 -nolisten tcp >/dev/null 2>&1 &
XVFB_PID=$!
sleep 2

echo "[SKACHK] Checking Chromium executable"
if [ ! -x /usr/bin/chromium ]; then
  echo "[SKACHK] ERROR: /usr/bin/chromium is missing or not executable" >&2
  exit 1
fi

echo "[SKACHK] Starting official imputnet/yt-session-generator with explicit Chromium path"
DISPLAY=:99 /opt/yt-session-generator/venv/bin/python \
  /opt/yt-session-generator/potoken-generator.py \
  --chrome-path /usr/bin/chromium --bind 127.0.0.1 --port 8080 &
POT_PID=$!

attempt=0
until node -e "fetch('http://127.0.0.1:8080/token').then(async r => { if (!r.ok) process.exit(1); const j = await r.json(); process.exit(j.potoken && j.visitor_data ? 0 : 1); }).catch(() => process.exit(1))"; do
  attempt=$((attempt + 1))
  if [ "$attempt" -ge 120 ]; then
    echo "[SKACHK] ERROR: YouTube session generator did not produce poToken/visitor_data within 6 minutes" >&2
    kill "$POT_PID" "$XVFB_PID" 2>/dev/null || true
    exit 1
  fi
  sleep 3
done

echo "[SKACHK] Official YouTube session generator returned poToken and visitor_data"
echo "[SKACHK] Starting Cobalt API"
exec node /app/src/cobalt
