variable "resource_group_name" {
  description = "Name of the Azure resource group for the landing zone."
  type        = string
  default     = "lztest-rg"
}

variable "environment" {
  description = "Environment tag value for the landing zone resources."
  type        = string
  default     = "test"
}

variable "location" {
  description = "Azure region for landing zone deployment."
  type        = string
  default     = "westeurope"
}

variable "landing_zone_prefix" {
  description = "Prefix used for resource naming and tagging."
  type        = string
  default     = "lztest"
}

variable "sql_administrator_login" {
  description = "Administrator login for Azure SQL Managed Instance."
  type        = string
  default     = "sqladminuser"
}

variable "sql_administrator_password" {
  description = "Administrator password for Azure SQL Managed Instance. Use secure storage or CI/CD secrets."
  type        = string
  sensitive   = true
}

variable "sql_managed_instance_name" {
  description = "Azure SQL Managed Instance name."
  type        = string
  default     = "lztest-mi"
}

variable "dms_service_name" {
  description = "Azure Database Migration Service instance name."
  type        = string
  default     = "lztest-dms"
}

variable "storage_sku_name" {
  description = "Storage replication SKU for migration staging and diagnostics."
  type        = string
  default     = "LRS"
}

variable "log_analytics_sku_name" {
  description = "Log Analytics workspace SKU."
  type        = string
  default     = "PerGB2018"
}

variable "log_analytics_retention_days" {
  description = "Log Analytics retention period in days."
  type        = number
  default     = 30
}

variable "vnet_name" {
  description = "Name of the landing zone virtual network."
  type        = string
  default     = "lztest-vnet"
}

variable "vnet_address_space" {
  description = "Address range for the landing zone virtual network."
  type        = string
  default     = "10.0.0.0/16"
}

variable "sql_mi_subnet_name" {
  description = "Subnet name delegated to SQL Managed Instance."
  type        = string
  default     = "sqlmi-subnet"
}

variable "dms_subnet_name" {
  description = "Subnet name delegated to Database Migration Service."
  type        = string
  default     = "dms-subnet"
}

variable "sql_mi_subnet_prefix" {
  description = "Address prefix for the SQL Managed Instance subnet."
  type        = string
  default     = "10.0.1.0/24"
}

variable "dms_subnet_prefix" {
  description = "Address prefix for the Database Migration Service subnet."
  type        = string
  default     = "10.0.2.0/24"
}

variable "private_dns_zone_name" {
  description = "Private DNS zone used by managed instance private endpoints."
  type        = string
  default     = "privatelink.database.windows.net"
}

variable "sql_sku_name" {
  description = "SKU name for Azure SQL Managed Instance."
  type        = string
  default     = "GP_Gen5"
}

variable "sql_vcores" {
  description = "Number of vCores for Azure SQL Managed Instance."
  type        = number
  default     = 8
}

variable "sql_storage_size_gb" {
  description = "Storage size in GB for Azure SQL Managed Instance."
  type        = number
  default     = 128
}

variable "sql_auto_backup_retention_days" {
  description = "Automatic backup retention for Azure SQL Managed Instance."
  type        = number
  default     = 7
}

variable "dms_sku_name" {
  description = "SKU name for Azure Database Migration Service."
  type        = string
  default     = "Standard_2vCores"
}
