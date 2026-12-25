#!/usr/bin/env bash
set -euo pipefail
RG=rg-sentinel-lab
NSG=nsg-open-test
MODE=${1:-run}

if [ "$MODE" = cleanup ]; then
  az network nsg delete -g "$RG" -n "$NSG"
  echo "Removed $NSG"
  exit 0
fi

az network nsg create -g "$RG" -n "$NSG" -o none
az network nsg rule create -g "$RG" --nsg-name "$NSG" -n allow-rdp-from-anywhere --priority 100 \
  --direction Inbound --access Allow --protocol Tcp --source-address-prefixes '*' \
  --destination-port-ranges 3389 --query "{rule:name, source:sourceAddressPrefix, port:destinationPortRange}" -o tsv
