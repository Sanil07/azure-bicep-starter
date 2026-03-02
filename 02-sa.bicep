param location string = resourceGroup().location

resource sa 'Microsoft.Storage/storageAccounts@2025-06-01' = {
  name: 'st01sanil001' // must be globally unique
  location: location
  sku: {
    name: 'Standard_LRS'
  }
  kind: 'StorageV2'
}
