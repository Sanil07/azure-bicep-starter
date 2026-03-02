var nsgname = 'nsg-swn-bicep'
var any = '*'

resource nsg 'Microsoft.Network/networkSecurityGroups@2025-05-01' = {
  name: nsgname
  location: resourceGroup().location
  properties: {
    securityRules: [
      {
        name: 'rulessh'
        properties: {
          description: 'allow ssh'
          protocol: 'Tcp'
          sourcePortRange: any
          destinationPortRange: '22'
          destinationAddressPrefix: '10.0.0.4'
          sourceAddressPrefix: any
          access: 'Allow'
          priority: 100
          direction: 'Inbound'
        }
      }
    ]
  }
}
