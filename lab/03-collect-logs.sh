#!/usr/bin/env bash
set -euo pipefail
RG=rg-sentinel-lab
LOC=swedencentral
LAW=law-sentinel-lab
VM=vm-win-lab
DCR=dcr-windows-lab

az extension add -n monitor-control-service --upgrade -o none
WS_ID=$(az monitor log-analytics workspace show -g "$RG" -n "$LAW" --query id -o tsv)
VM_ID=$(az vm show -g "$RG" -n "$VM" --query id -o tsv)

az vm extension set -g "$RG" --vm-name "$VM" -n AzureMonitorWindowsAgent \
  --publisher Microsoft.Azure.Monitor --enable-auto-upgrade true -o none

sed "s|__WORKSPACE_ID__|${WS_ID}|; s|__LOCATION__|${LOC}|" dcr.json > /tmp/dcr.json
az monitor data-collection rule create -g "$RG" -n "$DCR" --rule-file /tmp/dcr.json -o none
DCR_ID=$(az monitor data-collection rule show -g "$RG" -n "$DCR" --query id -o tsv)
az monitor data-collection rule association create -n "${DCR}-link" --rule-id "$DCR_ID" --resource "$VM_ID" -o none
az vm extension list -g "$RG" --vm-name "$VM" --query "[].{name:name, state:provisioningState}" -o table
