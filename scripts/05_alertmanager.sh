#!/usr/bin/env bash
set -euo pipefail
echo "==> Installing Alertmanager..."

ALERTMANAGER_VERSION="0.27.0"
cd /tmp

wget -q "https://github.com/prometheus/alertmanager/releases/download/v${ALERTMANAGER_VERSION}/alertmanager-${ALERTMANAGER_VERSION}.linux-amd64.tar.gz"
tar -xzf "alertmanager-${ALERTMANAGER_VERSION}.linux-amd64.tar.gz"
cd "alertmanager-${ALERTMANAGER_VERSION}.linux-amd64"

cp alertmanager /usr/local/bin/
cp amtool /usr/local/bin/
chown alertmanager:alertmanager /usr/local/bin/alertmanager
chown alertmanager:alertmanager /usr/local/bin/amtool

cp /home/ubuntu/observability-platform/configs/alertmanager/alertmanager.yml /etc/alertmanager/
cp /home/ubuntu/observability-platform/configs/alertmanager/templates/slack.tmpl /etc/alertmanager/templates/
chown -R alertmanager:alertmanager /etc/alertmanager
chown -R alertmanager:alertmanager /var/lib/alertmanager

cat > /etc/systemd/system/alertmanager.service << 'UNIT'
[Unit]
Description=Alertmanager
Wants=network-online.target
After=network-online.target

[Service]
User=alertmanager
Group=alertmanager
Type=simple
Restart=always
RestartSec=5s
ExecStart=/usr/local/bin/alertmanager \
    --config.file=/etc/alertmanager/alertmanager.yml \
    --storage.path=/var/lib/alertmanager \
    --web.listen-address=0.0.0.0:9093

[Install]
WantedBy=multi-user.target
UNIT

systemctl daemon-reload
systemctl enable alertmanager
systemctl start alertmanager
echo "==> Alertmanager installed and started"
