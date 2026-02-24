# Azure Data Platform (Bicep)

Infrastructure-as-Code (IaC) repo for deploying Azure data platform using **Bicep**.

This deployment is **subscription-scope**:
- `main.bicep` runs at **subscription** scope and creates the resource group.
- `modules/stack.bicep` runs at **resource group** scope and deploys the workload resources.

## What gets deployed

From the `stack.bicep` module, the repo deploys:

- **Resource Group** (created by `main.bicep`)
- **Storage Account (ADLS Gen2 optional)** + blob service retention settings
- **Azure Data Factory**
- **Azure Databricks Workspace**
- **Databricks Access Connector** (System Assigned Managed Identity)
- **RBAC Role Assignment**: *Storage Blob Data Contributor* to the Access Connector identity on the Storage Account

## Repo structure

```
infra/
  main.bicep
  deploy.sh
  parameters/
    dev.parameters.json
    prod.parameters.json
  modules/
    stack.bicep
    storage.bicep
    adf.bicep
    databricks.bicep
    rbac-storage-contributor.bicep
```

## Prerequisites

- Azure CLI installed: https://learn.microsoft.com/cli/azure/install-azure-cli
- Bicep installed (usually bundled with Azure CLI)
- Logged into Azure:
  ```sh
  az login
  ```

(Optional) Select the correct subscription:
```sh
az account set --subscription <subscription-id>
```

## Deploy

From the `infra/` directory:

```sh
chmod +x deploy.sh
./deploy.sh dev
```

Deploy production:

```sh
./deploy.sh prod
```

## Parameters

Environment parameter files are in:

- `infra/parameters/dev.parameters.json`
- `infra/parameters/prod.parameters.json`

Key parameters:
- `location` (e.g., `uksouth`)
- `environment` (e.g., `dev`, `prod`)
- `baseName` (naming prefix)
- `storageAccountSku` (e.g., `Standard_LRS`, `Standard_ZRS`)
- `enableHierarchicalNamespace` (`true` enables ADLS Gen2)
- `databricksPricingTier` (`standard` or `premium`)
- `disablePublicIp` (`true` enables Databricks “No Public IP”)

## Outputs

The deployment outputs include:
- Resource group name
- Storage account name and DFS endpoint
- Data Factory name
- Databricks Access Connector name/id
- Databricks workspace name/url

## Notes / conventions

- Names are generated in `modules/stack.bicep` to keep service modules reusable.
- RBAC is deployed after the Databricks Access Connector identity exists.
- This repo is a baseline; production deployments typically add:
  - Networking (VNet injection, private endpoints)
  - Diagnostic settings (Log Analytics)
  - Key Vault + CMK
  - Locking, policies, and CI/CD

## Troubleshooting

- If you get authorization errors, ensure your user/service principal has permissions to:
  - create resource groups (subscription scope)
  - deploy resources in the created RG
  - create role assignments (Owner or User Access Administrator)