#!/usr/bin/env bash
# Usage: tools/run-tests.sh [run|cleanup] [rule number or folder ...]
set -euo pipefail
RG=rg-sentinel-lab
VM=vm-win-lab
MODE=${1:-run}
shift || true
PAUSE=${PAUSE:-60}
cd "$(dirname "$0")/../detections"

if [ $# -eq 0 ]; then
  set -- */
fi

for arg in "$@"; do
  arg=${arg%/}
  dir=$arg
  [ -d "$dir" ] || for match in "$arg"-*/; do dir=${match%/}; break; done
  [ -f "$dir/test.ps1" ] || { echo "no test for $arg" >&2; exit 1; }
  echo "== $dir ($MODE) $(date -u +%H:%M:%S)"
  az vm run-command invoke -g "$RG" -n "$VM" --command-id RunPowerShellScript \
    --scripts @"$dir/test.ps1" --parameters "Mode=$MODE" --query "value[].message" -o tsv
  if [ "$MODE" = run ] && [ "$arg" != "${@: -1}" ]; then sleep "$PAUSE"; fi
done
