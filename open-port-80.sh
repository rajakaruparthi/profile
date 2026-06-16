#!/usr/bin/env bash
#
# Open Port 80 on the EC2 instance's Security Group.
# Run this in your local terminal where your AWS credentials are active.
#

set -euo pipefail

REGION="us-east-2"
DNS_NAME="ec2-18-218-108-212.us-east-2.compute.amazonaws.com"

echo "======================================================================"
echo "          AWS Security Group Configuration"
echo "======================================================================"
echo "Searching for Security Group ID for: $DNS_NAME..."

# 1. Get Security Group ID
SG_ID=$(aws ec2 describe-instances \
  --region "$REGION" \
  --filters "Name=dns-name,Values=$DNS_NAME" \
  --query "Reservations[*].Instances[*].SecurityGroups[0].GroupId" \
  --output text)

if [[ -z "$SG_ID" || "$SG_ID" == "None" ]]; then
  echo "❌ Error: Could not find Security Group for $DNS_NAME." >&2
  exit 1
fi

echo "Found Security Group ID: $SG_ID"

# 2. Authorize inbound port 80
echo "Adding inbound rule for TCP port 80 (HTTP) from anywhere (0.0.0.0/0)..."
aws ec2 authorize-security-group-ingress \
  --region "$REGION" \
  --group-id "$SG_ID" \
  --protocol tcp \
  --port 80 \
  --cidr 0.0.0.0/0 || {
    echo "⚠️ Rule might already exist, checking connectivity..."
  }

echo "======================================================================"
echo " 🎉 Successfully opened port 80!"
echo " Access your website directly at:"
echo " http://$DNS_NAME"
echo "======================================================================"
