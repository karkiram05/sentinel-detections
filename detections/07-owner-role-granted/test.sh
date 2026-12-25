#!/usr/bin/env bash
set -euo pipefail
RG=rg-sentinel-lab
ID=id-owner-test
MODE=${1:-run}
SCOPE=$(az group show -n "$RG" --query id -o tsv)

if [ "$MODE" = cleanup ]; then
  PRINCIPAL=$(az identity show -g "$RG" -n "$ID" --query principalId -o tsv 2>/dev/null || true)
  [ -n "$PRINCIPAL" ] || { echo "Nothing to remove"; exit 0; }
  for a in $(az role assignment list --scope "$SCOPE" --query "[?principalId=='$PRINCIPAL'].id" -o tsv); do
    az role assignment delete --ids "$a"
  done
  az identity delete -g "$RG" -n "$ID"
  echo "Removed $ID and its Owner role"
  exit 0
fi

PRINCIPAL=$(az identity create -g "$RG" -n "$ID" --query principalId -o tsv)
# A new identity takes a short while to replicate before roles can be assigned to it
sleep 30
az role assignment create --assignee-object-id "$PRINCIPAL" --assignee-principal-type ServicePrincipal \
  --role Owner --scope "$SCOPE" --query "{role:roleDefinitionName, scope:scope}" -o tsv
