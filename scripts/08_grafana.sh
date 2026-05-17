#!/usr/bin/env bash
set -euo pipefail

echo "==> Installing Grafana..."

# Prevent apt lock issues
export DEBIAN_FRONTEND=noninteractive

# Base dependencies
apt-get update -y
apt-get install -y apt-transport-https software-properties-common wget gnupg

# Keyring setup (CLEAN VERSION - ONLY ONE METHOD)
mkdir -p /usr/share/keyrings

wget -q -O - https://apt.grafana.com/gpg.key | \
gpg --dearmor | \
tee /usr/share/keyrings/grafana.gpg > /dev/null

# Repository (ONLY ONE SOURCE OF TRUTH)
echo "deb [signed-by=/usr/share/keyrings/grafana.gpg] https://apt.grafana.com stable main" \
    > /etc/apt/sources.list.d/grafana.list

apt-get update -y
apt-get install -y grafana

# Provisioning
mkdir -p /etc/grafana/provisioning
mkdir -p /var/lib/grafana/dashboards

cp -r /home/ubuntu/observability-platform/configs/grafana/provisioning/* \
    /etc/grafana/provisioning/ || true

cp /home/ubuntu/observability-platform/configs/grafana/dashboards/*.json \
    /var/lib/grafana/dashboards/ || true

chown -R grafana:grafana /etc/grafana/provisioning
chown -R grafana:grafana /var/lib/grafana/dashboards

# Admin config
sed -i 's/;admin_user = admin/admin_user = admin/' /etc/grafana/grafana.ini || true
sed -i 's/;admin_password = admin/admin_password = admin123/' /etc/grafana/grafana.ini || true

systemctl daemon-reload
systemctl enable grafana-server
systemctl restart grafana-server

echo "==> Grafana installed and running"
