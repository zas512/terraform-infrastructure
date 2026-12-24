#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
docker info >/dev/null
docker build -t tf-lab-api:local app
docker build -t tf-lab-proxy:local proxy
