terraform {
  backend "azurerm" {}

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 4.2"
    }
    random = {
      source  = "hashicorp/random"
      version = ">= 3.0"
    }
  }
}

provider "azurerm" {
  features {}
}

data "azurerm_client_config" "current" {}

resource "random_string" "storage_suffix" {
  length  = 8
  lower   = true
  upper   = false
  number  = true
  special = false
}

resource "azurerm_resource_group" "landing_zone" {
  name     = var.resource_group_name
  location = var.location
  tags = {
    environment   = var.environment
    landing_zone  = var.landing_zone_prefix
    workload      = "data-platform"
  }
}

resource "azurerm_log_analytics_workspace" "workspace" {
  name                = "${var.landing_zone_prefix}-law"
  location            = azurerm_resource_group.landing_zone.location
  resource_group_name = azurerm_resource_group.landing_zone.name
  sku                 = var.log_analytics_sku_name
  retention_in_days   = var.log_analytics_retention_days
  tags = {
    environment  = var.environment
    landing_zone = var.landing_zone_prefix
    workload     = "monitoring"
  }
}

resource "azurerm_key_vault" "vault" {
  name                        = "${var.landing_zone_prefix}-kv"
  location                    = azurerm_resource_group.landing_zone.location
  resource_group_name         = azurerm_resource_group.landing_zone.name
  tenant_id                   = data.azurerm_client_config.current.tenant_id
  sku_name                    = "standard"
  purge_protection_enabled    = true
  soft_delete_enabled         = true
  enabled_for_template_deployment = true
  enabled_for_disk_encryption  = false
  enabled_for_deployment       = false
  public_network_access_enabled = false

  tags = {
    environment  = var.environment
    landing_zone = var.landing_zone_prefix
    workload     = "security"
  }
}

resource "azurerm_virtual_network" "landing_zone" {
  name                = var.vnet_name
  location            = azurerm_resource_group.landing_zone.location
  resource_group_name = azurerm_resource_group.landing_zone.name
  address_space       = [var.vnet_address_space]

  tags = {
    environment  = var.environment
    landing_zone = var.landing_zone_prefix
    workload     = "network"
  }
}

resource "azurerm_subnet" "sqlmi" {
  name                 = var.sql_mi_subnet_name
  resource_group_name  = azurerm_resource_group.landing_zone.name
  virtual_network_name = azurerm_virtual_network.landing_zone.name
  address_prefixes     = [var.sql_mi_subnet_prefix]

  delegation {
    name = "delegation-sqlmi"
    service_delegation {
      name = "Microsoft.Sql/managedInstances"
      actions = [
        "Microsoft.Network/virtualNetworks/subnets/action"
      ]
    }
  }

  private_endpoint_network_policies = "Disabled"
  private_link_service_network_policies = "Enabled"
}

resource "azurerm_subnet" "dms" {
  name                 = var.dms_subnet_name
  resource_group_name  = azurerm_resource_group.landing_zone.name
  virtual_network_name = azurerm_virtual_network.landing_zone.name
  address_prefixes     = [var.dms_subnet_prefix]

  delegation {
    name = "delegation-dms"
    service_delegation {
      name = "Microsoft.DataMigration/services"
      actions = [
        "Microsoft.Network/virtualNetworks/subnets/action"
      ]
    }
  }

  private_endpoint_network_policies = "Disabled"
  private_link_service_network_policies = "Enabled"
}

resource "azurerm_private_dns_zone" "private_dns" {
  name                = var.private_dns_zone_name
  resource_group_name = azurerm_resource_group.landing_zone.name
  location            = "global"

  tags = {
    environment  = var.environment
    landing_zone = var.landing_zone_prefix
    workload     = "dns"
  }
}

resource "azurerm_private_dns_zone_virtual_network_link" "dns_link" {
  name                  = "${azurerm_private_dns_zone.private_dns.name}-${azurerm_virtual_network.landing_zone.name}-link"
  resource_group_name   = azurerm_resource_group.landing_zone.name
  private_dns_zone_name = azurerm_private_dns_zone.private_dns.name
  virtual_network_id    = azurerm_virtual_network.landing_zone.id
  registration_enabled  = false
}

resource "azurerm_storage_account" "migration_storage" {
  name                     = lower(format("%s%s", var.landing_zone_prefix, random_string.storage_suffix.result))
  resource_group_name      = azurerm_resource_group.landing_zone.name
  location                 = azurerm_resource_group.landing_zone.location
  account_tier             = "Standard"
  account_replication_type = var.storage_sku_name
  account_kind             = "StorageV2"

  min_tls_version             = "TLS1_2"
  allow_blob_public_access    = false
  allow_shared_key_access     = false
  supports_https_traffic_only = true

  tags = {
    environment  = var.environment
    landing_zone = var.landing_zone_prefix
    workload     = "migration"
  }
}

resource "azurerm_data_migration_service" "dms" {
  name                = var.dms_service_name
  location            = azurerm_resource_group.landing_zone.location
  resource_group_name = azurerm_resource_group.landing_zone.name
  sku_name            = var.dms_sku_name
  virtual_subnet_id   = azurerm_subnet.dms.id

  tags = {
    environment  = var.environment
    landing_zone = var.landing_zone_prefix
    workload     = "migration"
  }
}

resource "azurerm_sql_managed_instance" "sql_mi" {
  name                         = var.sql_managed_instance_name
  location                     = azurerm_resource_group.landing_zone.location
  resource_group_name          = azurerm_resource_group.landing_zone.name
  subnet_id                    = azurerm_subnet.sqlmi.id
  administrator_login          = var.sql_administrator_login
  administrator_login_password = var.sql_administrator_password
  sku_name                     = var.sql_sku_name
  vcores                       = var.sql_vcores
  storage_size_in_gb           = var.sql_storage_size_gb
  license_type                 = "LicenseIncluded"
  public_data_endpoint_enabled = false
  minimal_tls_version          = "1.2"
  proxy_override               = "Default"
  auto_backup_retention_days   = var.sql_auto_backup_retention_days
  timezone_id                  = "UTC"

  tags = {
    environment  = var.environment
    landing_zone = var.landing_zone_prefix
    workload     = "data-platform"
  }
}
