#!/usr/bin/env bash
#
# Deploy the static Portfolio website and its Python admin server to an AWS EC2 instance.
#
# Usage:
#   ./deploy-portfolio.sh --host <ec2-ip> [--key <path-to-pem>] [--user <username>]
#

set -euo pipefail

# ---------- Defaults ----------
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
KEY="/Users/rajakaruparthi/60day_sprint/raja_test.pem"
USER="ec2-user"
TARGET_DIR="~/portfolio"
PORT="8888"

# ---------- Parse Arguments ----------
HOST=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --host)       HOST="$2"; shift 2 ;;
    --key)        KEY="$2"; shift 2 ;;
    --user)       USER="$2"; shift 2 ;;
    --port)       PORT="$2"; shift 2 ;;
    -h|--help)
      echo "Usage: ./deploy-portfolio.sh --host <ec2-ip> [--key <path-to-pem>] [--user <username>] [--port <port>]"
      exit 0
      ;;
    *) echo "❌ Unknown argument: $1" >&2; exit 1 ;;
  esac
done

# ---------- Prompt for Host ----------
if [[ -z "$HOST" ]]; then
  read -p "🔑 Enter EC2 Public IP Address: " HOST
fi

# Expand tilde in key path if present
KEY="${KEY/#\~/$HOME}"

# ---------- Validation Checks ----------
if [[ ! -f "$KEY" ]]; then
  echo "❌ SSH private key file not found: $KEY" >&2
  exit 1
fi

echo "======================================================================"
echo "      Portfolio Website EC2 Deployment"
echo "======================================================================"
echo "Host:        $HOST"
echo "User:        $USER"
echo "Key:         $KEY"
echo "Target Dir:  $TARGET_DIR"
echo "======================================================================"

# ---------- Step 1: Package Portfolio Files ----------
echo "📦 Step 1: Packaging portfolio files..."
TEMP_TAR=$(mktemp /tmp/portfolio-deploy-XXXXXX.tar.gz)
trap 'rm -f "$TEMP_TAR"' EXIT

# Package all files in profile directory, excluding git repository and the script itself
cd "$SCRIPT_DIR"
tar --exclude='.git' --exclude='deploy-portfolio.sh' -czf "$TEMP_TAR" .

echo "✅ Package created successfully."

# ---------- Step 2: Transfer package to EC2 ----------
echo "🚀 Step 2: Transferring package to EC2..."
chmod 400 "$KEY"

# Ensure target directory exists on remote
ssh -i "$KEY" -o ConnectTimeout=10 -o StrictHostKeyChecking=accept-new "${USER}@${HOST}" "mkdir -p $TARGET_DIR"

# SCP the tarball
scp -i "$KEY" "$TEMP_TAR" "${USER}@${HOST}:${TARGET_DIR}/portfolio.tar.gz"

echo "✅ Transfer completed."

# ---------- Step 3: Unpack and Start server on EC2 ----------
echo "🚀 Step 3: Unpacking and starting server on remote host..."
ssh -i "$KEY" "${USER}@${HOST}" "
  cd $TARGET_DIR
  tar -xzf portfolio.tar.gz
  rm -f portfolio.tar.gz

  # Check if port is privileged (<=1024)
  SUDO_CMD=\"\"
  if [ \"${PORT}\" -le 1024 ]; then
    SUDO_CMD=\"sudo -E\"
  fi

  # Find and terminate any existing instance of server.py running on Port
  echo 'Stopping any existing portfolio server running on port ${PORT}...'
  PID=\$(sudo lsof -t -i:${PORT} || true)
  if [[ ! -z \"\$PID\" ]]; then
    echo \"Killing process \$PID...\"
    sudo kill -9 \$PID || true
  fi

  # Start the Python server in the background using nohup
  echo 'Starting portfolio Python server in the background...'
  PORT=${PORT} nohup \$SUDO_CMD python3 server.py > server.log 2>&1 &

  # Wait a moment to verify startup
  sleep 2
  
  # Check if server is running
  if sudo lsof -i:${PORT} > /dev/null; then
    echo '🎉 Portfolio server is running successfully on port ${PORT}!'
  else
    echo '❌ Error: Portfolio server failed to start. Check remote logs at \$TARGET_DIR/server.log'
    cat server.log
    exit 1
  fi
"

echo "======================================================================"
echo " 🎉 Deployment executed successfully!"
echo "----------------------------------------------------------------------"
echo " Access your website at: http://${HOST}:${PORT}"
echo "======================================================================"
