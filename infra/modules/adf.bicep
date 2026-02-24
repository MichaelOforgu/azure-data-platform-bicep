targetScope = 'resourceGroup'

param location string
param dataFactoryName string

resource dataFactory 'Microsoft.DataFactory/factories@2018-06-01' = {
  name: dataFactoryName
  location: location
}

output dataFactoryName string = dataFactory.name
output dataFactoryId string = dataFactory.id
