resource nsg 'Microsoft.Network/networkSecurityGroups@2025-05-01' existing = {
  name: 'nsg-swn-bicep'
}
resource vnet 'Microsoft.Network/virtualNetworks@2025-05-01' existing = { name: 'vnet-bicep-swn' }

resource subnet 'Microsoft.Network/virtualNetworks/subnets@2025-05-01' = {
  name: 'subnet1'
  parent: vnet
  properties: {
    addressPrefix: '10.0.0.0/24'
    networkSecurityGroup: { id: nsg.id }
  }
}
