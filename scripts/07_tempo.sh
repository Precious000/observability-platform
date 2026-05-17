#!/usr/bin/env bash
set -euo pipefail
echo "==> Installing Tempo..."

TEMPO_VERSION="2.4.1"
cd /tmp

wget -q "https://github.com/grafana/tempo/releases/download/v${TEMPO_VERSION}/tempo_${TEMPO_VERSION}_linux_amd64.tar.gz"
tar -xzf "tempo_${TEMPO_VERSION}_linux_amd64.tar.gz"
cp tempo /usr/local/bin/
chmod +x /usr/local/bin/tempo
chown tempo:tempo /usr/local/bin/tempo

mkdir -p /var/lib/tempo/{blocks,wal}
chown -R tempo:tempo /var/lib/tempo

cp /home/ubuntu/observability-platform/configs/tempo/tempo-config.yml /etc/tempo/
chown -R tempo:tempo /etc/tempo

cat > /etc/systemd/system/tempo.service << 'UNIT'
[Unit]
Description=Tempo Distributed Tracing
Wants=network-online.target
After=network-online.target

[Service]
User=tempo
Group=tempo
Type=simple
Restart=always
RestartSec=5s
ExecStart=/usr/local/bin/tempo \
    -config.file=/etc/tempo/tempo-config.yml

[Install]
WantedBy=multi-user.target
UNIT

systemctl daemon-reload
systemctl enable tempo
systemctl start tempo
echo "==> Tempo installed and started"
