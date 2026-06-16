#!/usr/bin/env bash
#
# Restart the portfolio Python server and Nginx on the AWS EC2 instance.
#

set -euo pipefail

KEY="/Users/rajakaruparthi/60day_sprint/raja_test.pem"
USER="ec2-user"
HOST="ec2-18-218-108-212.us-east-2.compute.amazonaws.com"
PORT="8888"
TARGET_DIR="~/portfolio"

echo "======================================================================"
echo "          Restarting AWS EC2 Portfolio Services"
echo "======================================================================"
echo "Connecting to: $HOST..."

ssh -i "$KEY" "${USER}@${HOST}" "
  # 1. Stop existing python server on port 8888
  echo 'Stopping remote portfolio server on port ${PORT}...'
  PID=\$(sudo lsof -t -i:${PORT} || true)
  if [[ ! -z \"\$PID\" ]]; then
    echo \"Killing process \$PID...\"
    sudo kill -9 \$PID || true
  fi

  # 2. Start Python server in background on port 8888
  echo 'Starting Python server locally on EC2...'
  cd $TARGET_DIR
  nohup python3 server.py > server.log 2>&1 &
  sleep 1.5

  # 3. Restart Nginx proxy
  echo 'Restarting Nginx service...'
  sudo systemctl restart nginx

  # 4. Check services status
  echo 'Checking status...'
  if sudo lsof -i:${PORT} > /dev/null; then
    echo '🎉 Python server is running successfully on port ${PORT}!'
  else
    echo '❌ Error: Python server failed to start. Check remote logs at \$TARGET_DIR/server.log'
    exit 1
  fi

  if sudo systemctl is-active --quiet nginx; then
    echo '🎉 Nginx is running and active!'
  else
    echo '❌ Error: Nginx failed to start.'
    exit 1
  fi
"

echo "======================================================================"
echo " 🎉 AWS services restarted successfully!"
echo " Access URL: https://$HOST"
echo "======================================================================"
