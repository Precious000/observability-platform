#!/usr/bin/env bash
set -euo pipefail
echo "==> Installing Prometheus..."

PROMETHEUS_VERSION="2.51.2"
cd /tmp

wget -q "https://github.com/prometheus/prometheus/releases/download/v${PROMETHEUS_VERSION}/prometheus-${PROMETHEUS_VERSION}.linux-amd64.tar.gz"
tar -xzf "prometheus-${PROMETHEUS_VERSION}.linux-amd64.tar.gz"
cd "prometheus-${PROMETHEUS_VERSION}.linux-amd64"

cp prometheus /usr/local/bin/
cp promtool /usr/local/bin/
cp -r consoles /etc/prometheus/
cp -r console_libraries /etc/prometheus/

chown prometheus:prometheus /usr/local/bin/prometheus
chown prometheus:prometheus /usr/local/bin/promtool
chown -R prometheus:prometheus /etc/prometheus

# Copy config files
cp /home/ubuntu/observability-platform/configs/prometheus/prometheus.yml /etc/prometheus/
cp /home/ubuntu/observability-platform/configs/prometheus/rules/*.yml /etc/prometheus/rules/
chown -R prometheus:prometheus /etc/prometheus

# Create systemd unit
cat > /etc/systemd/system/prometheus.service << 'UNIT'
[Unit]
Description=Prometheus Monitoring
Wants=network-online.target
After=network-online.target

[Service]
User=prometheus
Group=prometheus
Type=simple
Restart=always
RestartSec=5s
ExecStart=/usr/local/bin/prometheus \
    --config.file=/etc/prometheus/prometheus.yml \
    --storage.tsdb.path=/var/lib/prometheus \
    --storage.tsdb.retention.time=30d \
    --web.console.templates=/etc/prometheus/consoles \
    --web.console.libraries=/etc/prometheus/console_libraries \
    --web.listen-address=0.0.0.0:9090 \
    --web.enable-remote-write-receiver \
    --enable-feature=exemplar-storage

[Install]
WantedBy=multi-user.target
UNIT

systemctl daemon-reload
systemctl enable prometheus
systemctl start prometheus
echo "==> Prometheus installed and started"
