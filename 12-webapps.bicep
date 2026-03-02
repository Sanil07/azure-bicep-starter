resource aps 'Microsoft.Web/serverfarms@2025-03-01' = {
  location: resourceGroup().location
  name: 'plan-bicep-swn'
  kind: 'linux'
  sku: {
    name: 'F1'
    capacity: 1
  }
  properties: {
    name: 'plan-bicep-swn'
    reserved: true
  }
}

resource web 'Microsoft.Web/sites@2025-03-01' = {
  name: 'webapps123sa'
  location: resourceGroup().location
  kind: 'app,linux'
  properties: {
    serverFarmId: aps.id
    name: 'webappS123sa'
    siteConfig: {
      linuxFxVersion: 'PHP|8.3'
    }
  }
}
