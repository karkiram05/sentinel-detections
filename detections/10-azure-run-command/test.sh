#!/usr/bin/env bash
set -euo pipefail
RG=rg-sentinel-lab
VM=vm-win-lab
MODE=${1:-run}

if [ "$MODE" = cleanup ]; then
  echo "Nothing to remove: the command only reads the computer name"
  exit 0
fi

az vm run-command invoke -g "$RG" -n "$VM" --command-id RunPowerShellScript \
  --scripts 'hostname' --query "value[0].message" -o tsv
