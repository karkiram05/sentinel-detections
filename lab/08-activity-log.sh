#!/usr/bin/env bash
set -euo pipefail
RG=rg-sentinel-lab
WORKSPACE=law-sentinel-lab
WS_ID=$(az monitor log-analytics workspace show -g "$RG" -n "$WORKSPACE" --query id -o tsv)

az monitor diagnostic-settings subscription create \
  --name activity-to-sentinel \
  --location swedencentral \
  --workspace "$WS_ID" \
  --logs '[{"category":"Administrative","enabled":true},{"category":"Security","enabled":true},{"category":"Policy","enabled":true},{"category":"Alert","enabled":true}]' \
  -o none

az monitor diagnostic-settings subscription list --query "value[].{name:name, categories:join(', ', logs[?enabled].category)}" -o table
