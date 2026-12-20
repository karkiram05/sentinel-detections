#!/usr/bin/env bash
set -euo pipefail
RG=rg-sentinel-lab
LOC=swedencentral
VM=vm-win-lab
MYIP=${MYIP:?Set MYIP to your public IP address first}

az vm create -g "$RG" -n "$VM" -l "$LOC" \
  --image MicrosoftWindowsServer:WindowsServer:2022-datacenter-azure-edition-smalldisk:latest \
  --size Standard_B2als_v2 \
  --admin-username labadmin \
  --public-ip-sku Standard \
  --nsg-rule NONE \
  --assign-identity \
  -o none
az network nsg rule create -g "$RG" --nsg-name "${VM}NSG" -n allow-rdp-from-my-ip \
  --priority 1000 --protocol Tcp --access Allow \
  --source-address-prefixes "${MYIP}/32" --destination-port-ranges 3389 -o none
az vm auto-shutdown -g "$RG" -n "$VM" --time 2100 -o none
az vm show -d -g "$RG" -n "$VM" --query "{name:name, size:hardwareProfile.vmSize, state:powerState, publicIp:publicIps}" -o table
