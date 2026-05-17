#!/usr/bin/env bash
set -euo pipefail
echo "==> Installing OpenTelemetry Collector..."

OTEL_VERSION="0.97.0"
cd /tmp

wget -q "https://github.com/open-telemetry/opentelemetry-collector-releases/releases/download/v${OTEL_VERSION}/otelcol-contrib_${OTEL_VERSION}_linux_amd64.tar.gz"
tar -xzf "otelcol-contrib_${OTEL_VERSION}_linux_amd64.tar.gz"
cp otelcol-contrib /usr/local/bin/otelcol
chmod +x /usr/local/bin/otelcol

id otel &>/dev/null || useradd --no-create-home --shell /bin/false otel
chown otel:otel /usr/local/bin/otelcol

cp /home/ubuntu/observability-platform/configs/otel/otel-config.yml /etc/otel/
chown -R otel:otel /etc/otel

cat > /etc/systemd/system/otelcol.service << 'UNIT'
[Unit]
Description=OpenTelemetry Collector
Wants=network-online.target
After=network-online.target

[Service]
User=otel
Group=otel
Type=simple
Restart=always
RestartSec=5s
ExecStart=/usr/local/bin/otelcol \
    --config=/etc/otel/otel-config.yml

[Install]
WantedBy=multi-user.target
UNIT

systemctl daemon-reload
systemctl enable otelcol
systemctl start otelcol
echo "==> OTel Collector installed and started"
