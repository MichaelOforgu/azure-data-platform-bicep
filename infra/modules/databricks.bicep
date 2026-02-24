targetScope = 'resourceGroup'

param location string
param accessConnectorName string
param databricksWorkspaceName string
param databricksPricingTier string
param disablePublicIp bool
param managedResourceGroupId string

resource accessConnector 'Microsoft.Databricks/accessConnectors@2026-01-01' = {
  name: accessConnectorName
  location: location
  identity: {
    type: 'SystemAssigned'
  }
}

resource databricksWorkspace 'Microsoft.Databricks/workspaces@2023-02-01' = {
  name: databricksWorkspaceName
  location: location
  sku: {
    name: databricksPricingTier
  }
  properties: {
    managedResourceGroupId: managedResourceGroupId
    parameters: {
      enableNoPublicIp: {
        value: disablePublicIp
      }
    }
  }
  dependsOn: [
    accessConnector
  ]
}

output accessConnectorName string = accessConnector.name
output accessConnectorId string = accessConnector.id
output accessConnectorPrincipalId string = accessConnector.identity.principalId
output databricksWorkspaceName string = databricksWorkspace.name
output databricksWorkspaceUrl string = databricksWorkspace.properties.workspaceUrl
