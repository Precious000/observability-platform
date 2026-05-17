#!/usr/bin/env bash
set -euo pipefail
echo "==> Installing Loki..."

LOKI_VERSION="2.9.6"
cd /tmp

wget -q "https://github.com/grafana/loki/releases/download/v${LOKI_VERSION}/loki-linux-amd64.zip"
unzip -q loki-linux-amd64.zip
cp loki-linux-amd64 /usr/local/bin/loki
chmod +x /usr/local/bin/loki
chown loki:loki /usr/local/bin/loki

cp /home/ubuntu/observability-platform/configs/loki/loki-config.yml /etc/loki/
chown -R loki:loki /etc/loki
chown -R loki:loki /var/lib/loki

cat > /etc/systemd/system/loki.service << 'UNIT'
[Unit]
Description=Loki Log Aggregator
Wants=network-online.target
After=network-online.target

[Service]
User=loki
Group=loki
Type=simple
Restart=always
RestartSec=5s
ExecStart=/usr/local/bin/loki \
    -config.file=/etc/loki/loki-config.yml

[Install]
WantedBy=multi-user.target
UNIT

systemctl daemon-reload
systemctl enable loki
systemctl start loki
echo "==> Loki installed and started"
