# Common Bicep Infrastructure as Code Project

This repository contains a collection of Azure Bicep templates for provisioning and managing Azure cloud infrastructure. Each Bicep file represents a modular component that can be deployed independently or as part of a larger infrastructure deployment.

## Overview

This project demonstrates Infrastructure as Code (IaC) practices using Microsoft Azure Bicep language. Bicep is a domain-specific language (DSL) that simplifies writing Azure Resource Manager (ARM) templates with a cleaner, more readable syntax.

## Project Structure

The project is organized sequentially from foundational networking resources to compute and web app resources. Each file is prefixed with a number indicating the deployment order.

### File Directory

| File                                       | Component                | Description                                                                      |
| ------------------------------------------ | ------------------------ | -------------------------------------------------------------------------------- |
| [`01-rg.bicep`](01-rg.bicep:1)             | Resource Group           | Creates the base Azure Resource Group in Switzerland North region                |
| [`02-sa.bicep`](02-sa.bicep:1)             | Storage Account          | Provisions a single StorageV2 account with Standard LRS replication              |
| [`03-sacopy.bicep`](03-sacopy.bicep:1)     | Storage Accounts (Loop)  | Creates multiple storage accounts (2-3) using Bicep loops                        |
| [`04-vnet.bicep`](04-vnet.bicep:1)         | Virtual Network          | Sets up a virtual network with two subnets (10.0.0.0/16)                         |
| [`05-pip.bicep`](05-pip.bicep:1)           | Public IP Address        | Creates a static public IP address with Standard SKU                             |
| [`06-nic.bicep`](06-nic.bicep:1)           | Network Interface        | Configures a network interface with dynamic private IP and public IP association |
| [`07-nsh.bicep`](07-nsh.bicep:1)           | Network Security Group   | Defines NSG with security rules allowing SSH on port 22                          |
| [`08-cnsg.bicep`](08-cnsg.bicep:1)         | Connect NSG to Subnet    | Associates the NSG with a subnet for network security enforcement                |
| [`09-vm.bicep`](09-vm.bicep:1)             | Virtual Machine          | Creates a single Ubuntu 22.04 LTS VM with boot diagnostics                       |
| [`10-ss.bicep`](10-ss.bicep:1)             | VM with Availability Set | Deploys a VM within an Availability Set for high availability                    |
| [`11-datadisk.bicep`](11-datadisk.bicep:1) | VM with Data Disk        | Creates a VM with an attached 16GB data disk for additional storage              |
| [`12-webapps.bicep`](12-webapps.bicep:1)   | Web App                  | Provisions an Azure App Service with Linux runtime and PHP 8.3                   |

## Resource Details

### 1. Resource Group ([`01-rg.bicep`](01-rg.bicep:1))

```bicep
targetScope = 'subscription'
resource rg 'Microsoft.Resources/resourceGroups@2025-04-01' = {
  name: 'rg-01'
  location: 'switzerlandnorth'
}
```

- **Scope**: Subscription level
- **Location**: Switzerland North
- **Name**: rg-01

### 2. Primary Storage Account ([`02-sa.bicep`](02-sa.bicep:1))

```bicep
resource sa 'Microsoft.Storage/storageAccounts@2025-06-01' = {
  name: 'st01sanil001'
  location: location
  sku: { name: 'Standard_LRS' }
  kind: 'StorageV2'
}
```

- **Type**: StorageV2 (General Purpose v2)
- **Replication**: Standard LRS (Locally Redundant Storage)
- **Name**: Must be globally unique

### 3. Multiple Storage Accounts ([`03-sacopy.bicep`](03-sacopy.bicep:1))

- Uses Bicep `for` loop to create storage accounts st2 and st3
- Same configuration as primary storage account

### 4. Virtual Network ([`04-vnet.bicep`](04-vnet.bicep:1))

- **Name**: vnet-bicep-swn
- **Address Space**: 10.0.0.0/16
- **Subnets**:
  - subnet1: 10.0.0.0/24
  - subnet2: 10.0.1.0/24

### 5. Public IP Address ([`05-pip.bicep`](05-pip.bicep:1))

- **Name**: pip-bicep-swn
- **Allocation**: Static
- **SKU**: Standard

### 6. Network Interface ([`06-nic.bicep`](06-nic.bicep:1))

- **Name**: nic-bicep-swn
- **Associated with**: subnet1 and public IP
- **Private IP**: Dynamic allocation
- **References**: Existing vnet and pip resources

### 7. Network Security Group ([`07-nsh.bicep`](07-nsh.bicep:1))

- **Name**: nsg-swn-bicep
- **Security Rules**:
  - SSH (Port 22) inbound from any source to 10.0.0.4
  - Protocol: TCP
  - Priority: 100

### 8. NSG-Subnet Association ([`08-cnsg.bicep`](08-cnsg.bicep:1))

- Associates the NSG with subnet1
- Updates subnet properties with network security group reference

### 9. Virtual Machine ([`09-vm.bicep`](09-vm.bicep:1))

- **Name**: vm-swn-bicep
- **OS**: Ubuntu 22.04 LTS
- **Size**: Standard_b1s (budget-friendly)
- **Admin User**: Sanilwsd
- **Boot Diagnostics**: Enabled with storage account
- **Network**: Connected via nic-bicep-swn

### 10. VM with Availability Set ([`10-ss.bicep`](10-ss.bicep:1))

- Same VM configuration as 09-vm.bicep
- **Availability Set**: ss-bicep-swn
  - Platform Fault Domains: 2
  - Platform Update Domains: 5
  - SKU: Aligned (Managed disks)

### 11. VM with Data Disk ([`11-datadisk.bicep`](11-datadisk.bicep:1))

- Extends 10-ss.bicep with additional storage
- **Data Disk**: datadisk1
  - Size: 16 GB
  - Type: Standard_LRS
  - LUN: 0 (attached to VM)

### 12. Web App ([`12-webapps.bicep`](12-webapps.bicep:1))

- **App Service Plan**: plan-bicep-swn
  - SKU: F1 (Free tier)
  - Kind: Linux
  - Reserved: true
- **Web App**: webapps123sa
  - Runtime: PHP 8.3
  - Kind: app,linux

## Deployment Architecture

```
┌─────────────────────────────────────────┐
│       Resource Group (rg-01)            │
│     (Switzerland North)                 │
├─────────────────────────────────────────┤
│                                         │
│  ┌──────────────────────────────────┐  │
│  │   Virtual Network                │  │
│  │   (10.0.0.0/16)                  │  │
│  │                                  │  │
│  │  ┌──────────┐  ┌──────────┐    │  │
│  │  │ Subnet1  │  │ Subnet2  │    │  │
│  │  │10.0.0.0/24 10.0.1.0/24 │    │  │
│  │  └─────┬────┘  └──────────┘    │  │
│  │        │                       │  │
│  │        ├─► NSG (Security)      │  │
│  │        └─► NIC + Public IP     │  │
│  └────────────┬──────────────────┘  │
│               │                      │
│  ┌────────────▼──────┐               │
│  │   Compute         │               │
│  │  - VM             │               │
│  │  - Availability   │               │
│  │    Set            │               │
│  │  - Data Disk      │               │
│  └───────────────────┘               │
│                                     │
│  ┌─────────────────────────────┐   │
│  │   Storage                   │   │
│  │  - Storage Account (st01)   │   │
│  │  - Storage Accounts (st2,3) │   │
│  └─────────────────────────────┘   │
│                                     │
│  ┌─────────────────────────────┐   │
│  │   Web App Service           │   │
│  │  - App Service Plan         │   │
│  │  - Web App (PHP 8.3)        │   │
│  └─────────────────────────────┘   │
│                                     │
└─────────────────────────────────────┘
```

## Key Bicep Concepts Demonstrated

### 1. **Target Scope**

- Used in [`01-rg.bicep`](01-rg.bicep:1) to deploy at subscription level
- Allows creating resource groups

### 2. **Parameters**

- Used in [`02-sa.bicep`](02-sa.bicep:1) and [`03-sacopy.bicep`](03-sacopy.bicep:1)
- `location` parameter defaults to resource group location

### 3. **Variables**

- Demonstrated in [`07-nsh.bicep`](07-nsh.bicep:1) with `var nsgname` and `var any`
- Used for reusable values in resource definitions

### 4. **Loops**

- `for` loops in [`03-sacopy.bicep`](03-sacopy.bicep:1) to create multiple resources
- `range(2, 4)` creates resources for indices 2 and 3

### 5. **Existing Resources**

- Used extensively from [`06-nic.bicep`](06-nic.bicep:1) onwards
- `existing` keyword references resources created by other templates
- Enables modularity and separation of concerns

### 6. **Resource Dependencies**

- Implicit dependencies through resource references
- Example: [`06-nic.bicep`](06-nic.bicep:1) depends on vnet, subnet, and pip
- Example: [`09-vm.bicep`](09-vm.bicep:1) depends on nic and storage account

### 7. **Resource Properties Access**

- `resourceGroup().location` - gets current resource group location
- `sa.properties.primaryEndpoints.blob` - accesses storage account properties
- `nic.id`, `pip.id`, `avset.id` - resource IDs for associations

## Getting Started

### Prerequisites

- Azure subscription
- Azure CLI or Azure PowerShell
- Bicep CLI installed
- Appropriate permissions to create resources

### Deployment Steps

1. **Set up your environment**

   ```bash
   az login
   az account set --subscription <subscription-id>
   ```

2. **Create the resource group** (if not using 01-rg.bicep at subscription scope)

   ```bash
   az group create --name rg-01 --location switzerlandnorth
   ```

3. **Deploy individual or combined Bicep files**

   ```bash
   # Single file deployment
   az deployment group create \
     --resource-group rg-01 \
     --template-file 02-sa.bicep

   # Or create a main.bicep that references all modules
   az deployment group create \
     --resource-group rg-01 \
     --template-file main.bicep
   ```

### Important Security Notes

⚠️ **SECURITY WARNING**: The VM files contain hardcoded credentials:

- **Admin Username**: Sanilwsd
- **Admin Password**: Willson@071103

**Never** commit credentials to source control. Use instead:

- Azure Key Vault for secret management
- Managed identities for service-to-service authentication
- Bicep parameters with `@secure()` decorator for sensitive values

## Best Practices

1. **Parameterization**: Extend Bicep files with parameters for different environments
2. **Naming Conventions**: Follow Azure naming conventions for consistency
3. **Resource Tagging**: Add tags for cost allocation and organization
4. **Validation**: Always validate templates before deployment

   ```bash
   az deployment group validate --resource-group rg-01 --template-file file.bicep
   ```

5. **Modular Approach**: Break infrastructure into logical, reusable modules
6. **Documentation**: Document parameters and outputs for each module
7. **Version Control**: Use git to track changes and maintain deployment history

## Common Patterns Used

### Pattern 1: Resource Creation

```bicep
resource resourceName 'Microsoft.Namespace/resourceType@api-version' = {
  name: 'resourceName'
  location: resourceGroup().location
  properties: {
    // resource-specific configuration
  }
}
```

### Pattern 2: Referencing Existing Resources

```bicep
resource existingResource 'Microsoft.Namespace/resourceType@api-version' existing = {
  name: 'resourceName'
}
```

### Pattern 3: Looping Over Resources

```bicep
resource resources 'Microsoft.Namespace/resourceType@api-version' = [
  for i in range(start, count): {
    name: 'resourceName${i}'
    // configuration
  }
]
```

### Pattern 4: Cross-Resource References

```bicep
resource vm 'Microsoft.Compute/virtualMachines@2025-04-01' = {
  properties: {
    networkProfile: {
      networkInterfaces: [{ id: nic.id }]
    }
  }
}
```

## API Versions Used

- **Resource Groups**: 2025-04-01
- **Storage Accounts**: 2025-06-01
- **Virtual Networks**: 2025-05-01
- **Network Interfaces**: 2025-05-01
- **Public IP Addresses**: 2025-05-01
- **Network Security Groups**: 2025-05-01
- **Virtual Machines**: 2025-04-01
- **Availability Sets**: 2025-04-01
- **Managed Disks**: 2025-01-02
- **App Service Plans**: 2025-03-01
- **Web Sites**: 2025-03-01

## Resource Costs

This infrastructure uses:

- **Free/Budget Tier Resources**:
  - Virtual Machine: Standard_b1s (eligible for free tier if new account)
  - App Service: F1 (Free plan)
  - Storage: Standard_LRS
- **Potential Costs**:
  - Public IP address (Standard SKU) - ~3 USD/month
  - Storage accounts - Pay per GB used
  - VM if outside free tier - ~10-15 USD/month
  - Data disk - ~1-2 USD/month

## Troubleshooting

### Common Issues

1. **Storage Account Name Conflict**
   - Storage account names must be globally unique
   - Modify the name in [`02-sa.bicep`](02-sa.bicep:1) and [`03-sacopy.bicep`](03-sacopy.bicep:1)

2. **Resource Already Exists**
   - Ensure resource names are unique within the resource group
   - Check if resources were deployed in a previous run

3. **Deployment Failures**
   - Validate template: `az deployment group validate`
   - Check resource quotas in your subscription
   - Verify location availability for resource types

4. **SSH Connection Issues**
   - Verify NSG rule allows your IP (currently allows all sources)
   - Check VM public IP is correctly assigned
   - Ensure firewall rules on your machine allow outbound SSH

## Related Resources

- [Azure Bicep Documentation](https://learn.microsoft.com/en-us/azure/azure-resource-manager/bicep/)
- [Azure Resource Manager Reference](https://learn.microsoft.com/en-us/azure/templates/)
- [Bicep Best Practices](https://learn.microsoft.com/en-us/azure/azure-resource-manager/bicep/best-practices)
- [Azure CLI Deployment Commands](https://learn.microsoft.com/en-us/cli/azure/deployment)

## Contributing

When contributing to this project:

1. Follow the numbered file sequence for new resources
2. Document new resources in this README
3. Add comments to complex Bicep expressions
4. Test deployments in a development subscription
5. Never commit sensitive information (passwords, API keys, etc.)

## License

This project is provided as-is for educational and infrastructure deployment purposes.

## Author Notes

This collection demonstrates progressive infrastructure deployment using Bicep:

- **Phase 1** (01-03): Foundation - Resource Group and Storage
- **Phase 2** (04-08): Networking - Virtual Network, Security, and Connectivity
- **Phase 3** (09-11): Compute - Virtual Machines with various configurations
- **Phase 4** (12): Web Services - App Service for web applications

Each phase builds on previous components, demonstrating dependency management and modular IaC practices.
