#!/bin/bash
set -e

RG="$1"
LOCATION="$2"
PROJECT_NAME="$3" # Use 3rd arg if provided, else default

echo "🔍 Checking Azure CLI..."
az version >/dev/null

echo "🔍 Ensuring resource group exists..."
az group create \
  --name "$RG" \
  --location "$LOCATION" \
  >/dev/null

echo "🚀 Deploying Azure Migrate project via Bicep..."
az deployment group create \
  --name migrate-project \
  --resource-group "$RG" \
  --template-file bicep/migrateproject.bicep \
  --parameters location="$LOCATION" migrateProjectName="$PROJECT_NAME"

echo "✅ Azure Migrate project '$PROJECT_NAME' ready in resource group '$RG'"
