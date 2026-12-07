@description('Environment tag value used for resource grouping and naming.')
param environment string = 'test'

@description('Azure location for all landing zone resources.')
param location string = resourceGroup().location

@description('Prefix used for resource names to enforce a landing zone naming convention.')
param landingZonePrefix string = 'lztest'

@description('Administrator login name for the Azure SQL Managed Instance.')
param sqlAdministratorLogin string = 'sqladminuser'

@secure()
@description('Secure administrator password for Azure SQL Managed Instance. Supply this through a secure deployment parameter source.')
param sqlAdministratorPassword string

@description('Name of the Azure SQL Managed Instance to deploy.')
param sqlManagedInstanceName string = '${landingZonePrefix}-mi'

@description('Name of the Azure Database Migration Service instance.')
param dmsServiceName string = '${landingZonePrefix}-dms'

@description('Storage SKU used for migration staging and diagnostics.')
param storageSku string = 'Standard_LRS'

@description('Log Analytics workspace SKU used for monitoring and diagnostics.')
param logAnalyticsSku string = 'PerGB2018'

@description('Retention in days for diagnostic logs and monitoring telemetry.')
param logAnalyticsRetentionDays int = 30

@description('Virtual network name for the managed database landing zone.')
param vnetName string = '${landingZonePrefix}-vnet'

@description('Address space for the landing zone VNet.')
param vnetAddressPrefix string = '10.0.0.0/16'

@description('Name of the subnet delegated to managed instances.')
param sqlMiSubnetName string = 'sqlmi-subnet'

@description('Name of the subnet delegated to Database Migration Service.')
param dmsSubnetName string = 'dms-subnet'

@description('Address prefix for the SQL Managed Instance subnet.')
param sqlMiSubnetPrefix string = '10.0.1.0/24'

@description('Address prefix for the Database Migration Service subnet.')
param dmsSubnetPrefix string = '10.0.2.0/24'

@description('Private DNS zone for managed instance private endpoint name resolution.')
param privateDnsZoneName string = 'privatelink.database.windows.net'

var storageAccountName = toLower('${landingZonePrefix}${uniqueString(resourceGroup().id, landingZonePrefix)}sa')
var sqlMiSubnetId = '${resourceId('Microsoft.Network/virtualNetworks', vnetName)}/subnets/${sqlMiSubnetName}'
var dmsSubnetId = '${resourceId('Microsoft.Network/virtualNetworks', vnetName)}/subnets/${dmsSubnetName}'

resource logAnalyticsWorkspace 'Microsoft.OperationalInsights/workspaces@2023-04-01' = {
  name: '${landingZonePrefix}-law'
  location: location
  properties: {
    sku: {
      name: logAnalyticsSku
    }
    retentionInDays: logAnalyticsRetentionDays
  }
  tags: {
    environment: environment
    landingZone: landingZonePrefix
    workload: 'monitoring'
  }
}

resource keyVault 'Microsoft.KeyVault/vaults@2022-07-01' = {
  name: '${landingZonePrefix}-kv'
  location: location
  properties: {
    tenantId: subscription().tenantId
    sku: {
      family: 'A'
      name: 'standard'
    }
    accessPolicies: []
    enableSoftDelete: true
    enablePurgeProtection: true
    enabledForDeployment: false
    enabledForTemplateDeployment: true
    enabledForDiskEncryption: false
    publicNetworkAccess: 'Disabled'
  }
  tags: {
    environment: environment
    landingZone: landingZonePrefix
    workload: 'security'
  }
}

resource vnet 'Microsoft.Network/virtualNetworks@2023-05-01' = {
  name: vnetName
  location: location
  properties: {
    addressSpace: {
      addressPrefixes: [
        vnetAddressPrefix
      ]
    }
    subnets: [
      {
        name: sqlMiSubnetName
        properties: {
          addressPrefix: sqlMiSubnetPrefix
          delegations: [
            {
              name: 'delegation-sqlmi'
              properties: {
                serviceName: 'Microsoft.Sql/managedInstances'
              }
            }
          ]
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
        }
      }
      {
        name: dmsSubnetName
        properties: {
          addressPrefix: dmsSubnetPrefix
          delegations: [
            {
              name: 'delegation-dms'
              properties: {
                serviceName: 'Microsoft.DataMigration/services'
              }
            }
          ]
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
        }
      }
    ]
  }
  tags: {
    environment: environment
    landingZone: landingZonePrefix
    workload: 'network'
  }
}

resource privateDnsZone 'Microsoft.Network/privateDnsZones@2020-06-01' = {
  name: privateDnsZoneName
  location: 'global'
  tags: {
    environment: environment
    landingZone: landingZonePrefix
    workload: 'dns'
  }
}

resource privateDnsLink 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2020-06-01' = {
  name: '${privateDnsZone.name}/${vnet.name}-link'
  location: 'global'
  properties: {
    virtualNetwork: {
      id: vnet.id
    }
    registrationEnabled: false
  }
  dependsOn: [
    privateDnsZone
    vnet
  ]
}

resource storageAccount 'Microsoft.Storage/storageAccounts@2023-09-01' = {
  name: storageAccountName
  location: location
  sku: {
    name: storageSku
  }
  kind: 'StorageV2'
  properties: {
    minimumTlsVersion: 'TLS1_2'
    allowBlobPublicAccess: false
    allowSharedKeyAccess: false
    supportsHttpsTrafficOnly: true
  }
  tags: {
    environment: environment
    landingZone: landingZonePrefix
    workload: 'migration'
  }
}

resource dmsService 'Microsoft.DataMigration/services@2024-10-01-preview' = {
  name: dmsServiceName
  location: location
  sku: {
    name: 'Standard_2vCores'
  }
  properties: {
    virtualSubnetId: dmsSubnetId
  }
  tags: {
    environment: environment
    landingZone: landingZonePrefix
    workload: 'migration'
  }
}

resource sqlManagedInstance 'Microsoft.Sql/managedInstances@2024-04-01-preview' = {
  name: sqlManagedInstanceName
  location: location
  sku: {
    name: 'GP_Gen5_8'
    tier: 'GeneralPurpose'
    capacity: 8
  }
  properties: {
    administratorLogin: sqlAdministratorLogin
    administratorLoginPassword: sqlAdministratorPassword
    subnetId: sqlMiSubnetId
    licenseType: 'LicenseIncluded'
    publicDataEndpointEnabled: false
    minimalTlsVersion: '1.2'
    autoBackupRetentionDays: 7
    maintenanceConfigurationId: '/subscriptions/${subscription().subscriptionId}/providers/Microsoft.Maintenance/maintenanceConfigurations/SQL_Default'
    proxyOverride: 'Default'
    timezoneId: 'UTC'
    storageSizeInGB: 128
  }
  dependsOn: [
    vnet
  ]
  tags: {
    environment: environment
    landingZone: landingZonePrefix
    workload: 'data-platform'
  }
}

output sqlManagedInstanceResourceId string = sqlManagedInstance.id
output dmsServiceResourceId string = dmsService.id
output storageAccountResourceId string = storageAccount.id
output logAnalyticsWorkspaceId string = logAnalyticsWorkspace.id
