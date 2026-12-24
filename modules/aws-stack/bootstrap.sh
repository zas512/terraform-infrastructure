#!/bin/bash
set -eu
mkdir -p /opt/tf-lab
printf 'Terraform compute is ready\n' >/opt/tf-lab/index.html
cat >/etc/systemd/system/tf-lab.service <<'UNIT'
[Unit]
Description=Terraform lab HTTP endpoint
After=network-online.target
[Service]
User=nobody
WorkingDirectory=/opt/tf-lab
ExecStart=/usr/bin/python3 -m http.server 8080 --bind 127.0.0.1
Restart=on-failure
NoNewPrivileges=true
[Install]
WantedBy=multi-user.target
UNIT
systemctl daemon-reload
systemctl enable --now tf-lab
