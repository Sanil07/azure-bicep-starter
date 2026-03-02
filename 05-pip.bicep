resource pip 'Microsoft.Network/publicIPAddresses@2025-05-01' = {
  name: 'pip-bicep-swn'
  location: resourceGroup().location
  properties: {
    publicIPAllocationMethod: 'Static'
  }
  sku: {
    name: 'Standard'
  }
}
