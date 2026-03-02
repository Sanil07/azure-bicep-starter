resource vnet 'Microsoft.Network/virtualNetworks@2025-05-01' = {
  name: 'vnet-bicep-swn'
  location: resourceGroup().location
  properties: {
    addressSpace: { addressPrefixes: ['10.0.0.0/16'] }
    subnets: [
      {
        name: 'subnet1'
        properties: { addressPrefix: '10.0.0.0/24' }
      }
      { name: 'subnet2', properties: { addressPrefix: '10.0.1.0/24' } }
    ]
  }
}
