#!/usr/bin/env bash
set -euo pipefail

ENVIRONMENT="${1:-dev}"
LOCATION="uksouth"
DEPLOYMENT_NAME="data-platform-${ENVIRONMENT}-$(date +%Y%m%d%H%M%S)"

az deployment sub create \
  --name "${DEPLOYMENT_NAME}" \
  --location "${LOCATION}" \
  --template-file "./main.bicep" \
  --parameters @"./parameters/${ENVIRONMENT}.parameters.json"