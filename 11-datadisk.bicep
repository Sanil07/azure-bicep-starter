resource nic 'Microsoft.Network/networkInterfaces@2025-05-01' existing = { name: 'nic-bicep-swn' }
resource sa 'Microsoft.Storage/storageAccounts@2025-06-01' existing = { name: 'st01sanil001' }
var bootendpoint = sa.properties.primaryEndpoints.blob

resource avset 'Microsoft.Compute/availabilitySets@2025-04-01' = {
  location: resourceGroup().location
  name: 'ss-bicep-swn'
  sku: {
    name: 'Aligned'
  }
  properties: {
    platformFaultDomainCount: 2
    platformUpdateDomainCount: 5
  }
}

resource datadisk 'Microsoft.Compute/disks@2025-01-02' = {
  location: resourceGroup().location
  name: 'datadisk1'
  sku: {
    name: 'Standard_LRS'
  }
  properties: {
    creationData: {
      createOption: 'Empty'
    }
    diskSizeGB: 16
  }
}

resource vm 'Microsoft.Compute/virtualMachines@2025-04-01' = {
  location: resourceGroup().location
  name: 'vm-swn-bicep'
  properties: {
    availabilitySet: {
      id: avset.id
    }
    hardwareProfile: { vmSize: 'Standard_b1s' }
    osProfile: {
      computerName: 'vm-swn-bicep'
      adminUsername: 'Sanilwsd'
      adminPassword: 'Willson@071103'
      linuxConfiguration: { disablePasswordAuthentication: false }
    }
    storageProfile: {
      imageReference: { publisher: 'Canonical', offer: 'ubuntu-22_04-lts', sku: 'server', version: 'latest' }
      osDisk: {
        name: 'os-disk-vm-swn-bicep'
        caching: 'ReadWrite'
        createOption: 'FromImage'
        managedDisk: {
          storageAccountType: 'Standard_LRS'
        }
      }
      dataDisks: [
        {
          createOption: 'Attach'
          lun: 0
          managedDisk: {
            id: datadisk.id
          }
        }
      ]
    }
    networkProfile: {
      networkInterfaces: [{ id: nic.id }]
    }
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
        storageUri: bootendpoint
      }
    }
  }
}
