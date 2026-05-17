#!/usr/bin/env bash
set -euo pipefail
echo "==> Installing base dependencies..."

apt-get update -y
apt-get install -y \
    curl wget unzip tar git \
    python3 python3-pip python3-venv \
    jq net-tools

# Create system users for each service
for user in prometheus alertmanager loki tempo otel; do
    id "$user" &>/dev/null || useradd --no-create-home --shell /bin/false "$user"
done

# Create directories
mkdir -p /var/lib/prometheus
mkdir -p /var/lib/alertmanager
mkdir -p /var/lib/loki
mkdir -p /var/lib/tempo
mkdir -p /var/log/observability
mkdir -p /etc/prometheus/rules
mkdir -p /etc/alertmanager/templates
mkdir -p /etc/loki
mkdir -p /etc/tempo
mkdir -p /etc/otel

chown prometheus:prometheus /var/lib/prometheus
chown alertmanager:alertmanager /var/lib/alertmanager
chown loki:loki /var/lib/loki
chown tempo:tempo /var/lib/tempo

echo "==> Base setup complete"
