#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../examples/local"
url=$(terraform output -raw url)
curl -fsS --retry 5 --retry-all-errors --retry-delay 1 "$url/health"
before=$(curl -fsS "$url/" | python3 -c 'import json,sys; print(json.load(sys.stdin)["count"])')
after=$(curl -fsS -X POST "$url/increment" | python3 -c 'import json,sys; print(json.load(sys.stdin)["count"])')
test "$after" -eq "$((before+1))"
printf '\nIncrement persisted: %s -> %s\n' "$before" "$after"
