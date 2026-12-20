#!/usr/bin/env bash
set -euo pipefail
RG=rg-sentinel-lab
LOC=swedencentral
LAW=law-sentinel-lab

for ns in Microsoft.OperationalInsights Microsoft.OperationsManagement Microsoft.SecurityInsights Microsoft.Insights Microsoft.Compute Microsoft.Network; do
  az provider register -n "$ns" --wait -o none
done

az group create -n "$RG" -l "$LOC" -o none
az monitor log-analytics workspace create -g "$RG" -n "$LAW" -l "$LOC" --quota 0.5 -o none
WS_ID=$(az monitor log-analytics workspace show -g "$RG" -n "$LAW" --query id -o tsv)
az rest --method put \
  --url "https://management.azure.com${WS_ID}/providers/Microsoft.SecurityInsights/onboardingStates/default?api-version=2024-03-01" \
  --body '{"properties":{}}' -o none
az monitor log-analytics workspace show -g "$RG" -n "$LAW" --query "{name:name, location:location, dailyCapGb:workspaceCapping.dailyQuotaGb}" -o table
