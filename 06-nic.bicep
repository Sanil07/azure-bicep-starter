resource vnet 'Microsoft.Network/virtualNetworks@2025-05-01' existing = {
  name: 'vnet-bicep-swn'
}
resource subnet 'Microsoft.Network/virtualNetworks/subnets@2025-05-01' existing = {
  parent: vnet
  name: 'subnet1'
}
resource pip 'Microsoft.Network/publicIPAddresses@2025-05-01' existing = {
  name: 'pip-bicep-swn'
}
resource nic 'Microsoft.Network/networkInterfaces@2025-05-01' = {
  name: 'nic-bicep-swn'
  location: resourceGroup().location
  properties: {
    ipConfigurations: [
      {
        name: 'ipconfig1'
        properties: {
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: subnet.id
          }
          publicIPAddress: {
            id: pip.id
          }
        }
      }
    ]
  }
}
