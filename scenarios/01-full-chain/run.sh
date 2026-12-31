#!/usr/bin/env bash
# Usage: scenarios/01-full-chain/run.sh [run|cleanup]
set -euo pipefail
RG=rg-sentinel-lab
VM=vm-win-lab
MODE=${1:-run}
HERE=$(cd "$(dirname "$0")" && pwd)
ROOT=$(cd "$HERE/../.." && pwd)
PAUSE=${PAUSE:-120}

steps=(
  "1 Guess a password, then log in|$ROOT/detections/02-password-guessing-then-success/test.ps1"
  "2 Encoded PowerShell runs discovery|$HERE/discovery.ps1"
  "3 Create a backdoor admin account|$ROOT/detections/03-new-local-admin/test.ps1"
  "4 Install a service that starts with Windows|$ROOT/detections/09-new-service-installed/test.ps1"
)

for i in "${!steps[@]}"; do
  name=${steps[$i]%%|*}
  script=${steps[$i]#*|}
  echo "== step $name ($MODE) $(date -u +%H:%M:%S)"
  az vm run-command invoke -g "$RG" -n "$VM" --command-id RunPowerShellScript \
    --scripts @"$script" --parameters "Mode=$MODE" --query "value[0].message" -o tsv
  if [ "$MODE" = run ] && [ "$i" -lt $(( ${#steps[@]} - 1 )) ]; then sleep "$PAUSE"; fi
done
