targetScope = 'subscription'

@description('The Azure region where resources will be deployed')
param location string = 'uksouth'

@description('Environment name (e.g., dev, test, prod)')
param environment string = 'dev'

@description('Base name for resources')
param baseName string = 'tfl'

@description('Storage Account SKU')
@allowed([
  'Standard_LRS'
  'Standard_ZRS'
  'Standard_GRS'
])
param storageAccountSku string = 'Standard_LRS'

@description('Enable hierarchical namespace for ADLS Gen2')
param enableHierarchicalNamespace bool = true

@description('Databricks workspace pricing tier')
@allowed([
  'standard'
  'premium'
])
param databricksPricingTier string = 'premium'

@description('Disable public IP for Databricks workspace (No Public IP)')
param disablePublicIp bool = true

var resourceGroupName = 'rg-${baseName}-${environment}'

resource rg 'Microsoft.Resources/resourceGroups@2021-04-01' = {
  name: resourceGroupName
  location: location
  tags: {
    Environment: environment
    ManagedBy: 'Bicep'
    Purpose: 'DataPlatform'
    Organization: 'TransportForLondon'
    Project: 'Analytics-Pipeline'
  }
}

module stack './modules/stack.bicep' = {
  name: 'data-platform-stack'
  scope: rg
  params: {
    location: location
    environment: environment
    baseName: baseName
    storageAccountSku: storageAccountSku
    enableHierarchicalNamespace: enableHierarchicalNamespace
    databricksPricingTier: databricksPricingTier
    disablePublicIp: disablePublicIp
  }
}

output resourceGroupName string = rg.name
output storageAccountName string = stack.outputs.storageAccountName
output storageAccountPrimaryDfsEndpoint string = stack.outputs.storageAccountPrimaryDfsEndpoint
output dataFactoryName string = stack.outputs.dataFactoryName
output accessConnectorName string = stack.outputs.accessConnectorName
output accessConnectorId string = stack.outputs.accessConnectorId
output databricksWorkspaceName string = stack.outputs.databricksWorkspaceName
output databricksWorkspaceUrl string = stack.outputs.databricksWorkspaceUrl
