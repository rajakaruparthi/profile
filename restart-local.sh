#!/usr/bin/env bash
#
# Restart the local portfolio Python server.
#

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PORT="8888"

echo "======================================================================"
echo "          Restarting Local Portfolio Server"
echo "======================================================================"

# Find and kill any existing local server running on port 8888
echo "Checking for existing server on port ${PORT}..."
PID=$(lsof -t -i:${PORT} || true)
if [[ ! -z "$PID" ]]; then
  echo "Stopping local server (PID: $PID)..."
  kill -9 "$PID" || true
  sleep 1
fi

# Start the Python server locally in the background
echo "Starting local Python server on port ${PORT}..."
cd "$SCRIPT_DIR"
nohup python3 server.py > server_local.log 2>&1 &

# Wait a moment to verify startup
sleep 1.5

if lsof -i:${PORT} > /dev/null; then
  NEW_PID=$(lsof -t -i:${PORT})
  echo "🎉 Local server is running successfully on PID: ${NEW_PID}!"
  echo "Access URL: http://localhost:${PORT}"
else
  echo "❌ Error: Local server failed to start. Check logs at $SCRIPT_DIR/server_local.log"
  exit 1
fi
echo "======================================================================"
