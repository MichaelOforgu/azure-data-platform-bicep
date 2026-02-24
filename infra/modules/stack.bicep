targetScope = 'resourceGroup'

param location string
param environment string
param baseName string
param storageAccountSku string
param enableHierarchicalNamespace bool
param databricksPricingTier string
param disablePublicIp bool

// Naming (centralized here)
var storageAccountName = toLower('st${baseName}${environment}${uniqueString(resourceGroup().id)}')
var dataFactoryName = toLower('adf-${baseName}-${environment}')
var accessConnectorName = toLower('ac-databricks-${baseName}-${environment}')
var databricksWorkspaceName = toLower('dbw-${baseName}-${environment}')
var managedResourceGroupName = 'databricks-rg-${databricksWorkspaceName}-${uniqueString(databricksWorkspaceName, resourceGroup().id)}'
var managedResourceGroupId = subscriptionResourceId('Microsoft.Resources/resourceGroups', managedResourceGroupName)

module storage './storage.bicep' = {
  name: 'storage'
  params: {
    location: location
    storageAccountName: storageAccountName
    storageAccountSku: storageAccountSku
    enableHierarchicalNamespace: enableHierarchicalNamespace
  }
}

module adf './adf.bicep' = {
  name: 'adf'
  params: {
    location: location
    dataFactoryName: dataFactoryName
  }
}

module databricks './databricks.bicep' = {
  name: 'databricks'
  params: {
    location: location
    accessConnectorName: accessConnectorName
    databricksWorkspaceName: databricksWorkspaceName
    databricksPricingTier: databricksPricingTier
    disablePublicIp: disablePublicIp
    managedResourceGroupId: managedResourceGroupId
  }
}

module rbac './rbac-storage-blob-contributor.bicep' = {
  name: 'rbac-storage-blob-contributor'
  params: {
    storageAccountName: storage.outputs.storageAccountName
    principalId: databricks.outputs.accessConnectorPrincipalId
  }
}

output storageAccountName string = storage.outputs.storageAccountName
output storageAccountPrimaryDfsEndpoint string = storage.outputs.storageAccountPrimaryDfsEndpoint
output dataFactoryName string = adf.outputs.dataFactoryName
output accessConnectorName string = databricks.outputs.accessConnectorName
output accessConnectorId string = databricks.outputs.accessConnectorId
output databricksWorkspaceName string = databricks.outputs.databricksWorkspaceName
output databricksWorkspaceUrl string = databricks.outputs.databricksWorkspaceUrl
