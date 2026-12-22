#!/usr/bin/env bash
set -euo pipefail
RG=rg-sentinel-lab
VM=vm-win-lab
MODE=${1:-run}
PAUSE=${PAUSE:-60}
cd "$(dirname "$0")"

for dir in 02-password-guessing-then-success 01-encoded-powershell 03-new-local-admin 04-new-scheduled-task 05-run-key-persistence; do
  echo "== $dir ($MODE) $(date -u +%H:%M:%S)"
  az vm run-command invoke -g "$RG" -n "$VM" --command-id RunPowerShellScript \
    --scripts @"$dir/test.ps1" --parameters "Mode=$MODE" --query "value[].message" -o tsv
  if [ "$MODE" = run ]; then sleep "$PAUSE"; fi
done
