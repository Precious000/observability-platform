#!/usr/bin/env bash
set -euo pipefail

echo "==> Installing Demo App..."

export DEBIAN_FRONTEND=noninteractive

# Wait for apt lock (fix race condition from Terraform parallel runs)
while sudo fuser /var/lib/dpkg/lock-frontend >/dev/null 2>&1; do
    echo "Waiting for apt lock..."
    sleep 3
done

apt-get update -y

# CRITICAL FIX: adds pkg_resources support
apt-get install -y python3 python3-pip python3-venv python3-setuptools

# App setup
mkdir -p /opt/demo-app
cd /opt/demo-app

python3 -m venv venv
source venv/bin/activate

# CRITICAL FIX: stabilise packaging system
pip install --upgrade pip setuptools wheel

export PIP_NO_BUILD_ISOLATION=1

# Install dependencies
pip install --quiet --only-binary=:all: grpcio==1.75.1

pip install --quiet \
    flask==3.0.3 \
    prometheus-client==0.20.0 \
    gunicorn==21.2.0 \
    opentelemetry-api==1.27.0 \
    opentelemetry-sdk==1.27.0 \
    opentelemetry-instrumentation-flask==0.48b0 \
    opentelemetry-exporter-otlp-proto-grpc==1.27.0 \
    grpcio==1.75.1

# Copy application
cp /home/ubuntu/observability-platform/configs/demo-app/main.py /opt/demo-app/

# User
id demo-app &>/dev/null || useradd --no-create-home --shell /bin/false demo-app
chown -R demo-app:demo-app /opt/demo-app

# Systemd service
cat > /etc/systemd/system/demo-app.service << 'UNIT'
[Unit]
Description=Demo Application
Wants=network-online.target
After=network-online.target otelcol.service

[Service]
User=demo-app
Group=demo-app
Type=simple
Restart=always
RestartSec=5s
WorkingDirectory=/opt/demo-app
Environment="OTEL_EXPORTER_OTLP_ENDPOINT=http://localhost:4317"
Environment="OTEL_SERVICE_NAME=demo-app"
ExecStart=/opt/demo-app/venv/bin/gunicorn \
    --bind 0.0.0.0:8080 \
    --workers 2 \
    main:app

[Install]
WantedBy=multi-user.target
UNIT

systemctl daemon-reload
systemctl enable demo-app
systemctl restart demo-app

echo "==> Demo App installed and started"
