output "sql_managed_instance_id" {
  description = "Resource ID of the deployed Azure SQL Managed Instance."
  value       = azurerm_sql_managed_instance.sql_mi.id
}

output "dms_service_id" {
  description = "Resource ID of the Azure Database Migration Service instance."
  value       = azurerm_data_migration_service.dms.id
}

output "storage_account_id" {
  description = "Resource ID of the migration storage account."
  value       = azurerm_storage_account.migration_storage.id
}

output "log_analytics_workspace_id" {
  description = "Resource ID of the Log Analytics workspace."
  value       = azurerm_log_analytics_workspace.workspace.id
}

output "key_vault_id" {
  description = "Resource ID of the Key Vault created for the landing zone."
  value       = azurerm_key_vault.vault.id
}
