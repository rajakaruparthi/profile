#!/usr/bin/env bash
#
# Install Nginx, generate a self-signed certificate, and configure a reverse proxy to HTTPS on EC2.
#

set -euo pipefail

DNS_NAME="ec2-18-218-108-212.us-east-2.compute.amazonaws.com"
PORT="8888"

echo "======================================================================"
echo "          Setting up Nginx & HTTPS on EC2"
echo "======================================================================"

# 1. Install Nginx
echo "--> Installing Nginx..."
if command -v dnf &> /dev/null; then
  sudo dnf install -y nginx
elif command -v yum &> /dev/null; then
  sudo yum install -y nginx
else
  sudo apt-get update && sudo apt-get install -y nginx
fi

# 2. Generate self-signed certificate
echo "--> Generating self-signed SSL certificate..."
sudo mkdir -p /etc/nginx/ssl
sudo openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
  -keyout /etc/nginx/ssl/nginx.key \
  -out /etc/nginx/ssl/nginx.crt \
  -subj "/CN=${DNS_NAME}"

# 3. Increase server_names_hash_bucket_size in main nginx.conf if not set
echo "--> Configuring Nginx server_names_hash_bucket_size..."
if ! grep -q "server_names_hash_bucket_size" /etc/nginx/nginx.conf; then
  sudo sed -i '/http {/a \    server_names_hash_bucket_size 128;' /etc/nginx/nginx.conf
fi

# 4. Create Nginx Configuration
echo "--> Creating Nginx configuration /etc/nginx/conf.d/portfolio.conf..."
cat << EOF | sudo tee /etc/nginx/conf.d/portfolio.conf
server {
    listen 80;
    server_name ${DNS_NAME};
    return 301 https://\$host\$request_uri;
}

server {
    listen 443 ssl;
    server_name ${DNS_NAME};

    ssl_certificate /etc/nginx/ssl/nginx.crt;
    ssl_certificate_key /etc/nginx/ssl/nginx.key;

    client_max_body_size 10M;

    location / {
        proxy_pass http://127.0.0.1:${PORT};
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
    }
}
EOF

# 5. Validate and Restart Nginx
echo "--> Validating Nginx configuration..."
sudo nginx -t

echo "--> Enabling and restarting Nginx..."
sudo systemctl enable nginx
sudo systemctl restart nginx

echo "======================================================================"
echo " 🎉 HTTPS Setup Completed!"
echo " Access URL: https://${DNS_NAME}"
echo "======================================================================"
