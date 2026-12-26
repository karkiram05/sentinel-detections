#!/usr/bin/env bash
set -euo pipefail
RG=rg-sentinel-lab
ID=id-github-deploy
REPO=karkiram05/sentinel-detections
# GitHub puts the owner and repository IDs in the token subject, so a new repository with the same name is not trusted
read -r REPO_ID OWNER_ID < <(curl -sSf "https://api.github.com/repos/$REPO" | python3 -c 'import json,sys; d=json.load(sys.stdin); print(d["id"], d["owner"]["id"])')
SUBJECT="repo:${REPO%%/*}@$OWNER_ID/${REPO#*/}@$REPO_ID:ref:refs/heads/main"

az identity create -g "$RG" -n "$ID" -o none
PRINCIPAL=$(az identity show -g "$RG" -n "$ID" --query principalId -o tsv)

az identity federated-credential create -g "$RG" --identity-name "$ID" -n github-main \
  --issuer https://token.actions.githubusercontent.com \
  --subject "$SUBJECT" \
  --audiences api://AzureADTokenExchange -o none

# A new identity takes a short while to replicate before roles can be assigned to it
sleep 30
az role assignment create --assignee-object-id "$PRINCIPAL" --assignee-principal-type ServicePrincipal \
  --role "Microsoft Sentinel Contributor" --scope "$(az group show -n "$RG" --query id -o tsv)" -o none

echo "GitHub repository variables:"
echo "AZURE_CLIENT_ID=$(az identity show -g "$RG" -n "$ID" --query clientId -o tsv)"
echo "AZURE_TENANT_ID=$(az account show --query tenantId -o tsv)"
echo "AZURE_SUBSCRIPTION_ID=$(az account show --query id -o tsv)"
az role assignment list --assignee "$PRINCIPAL" --all --query "[].{role:roleDefinitionName, scope:scope}" -o table
