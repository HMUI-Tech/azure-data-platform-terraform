output "resource_group" {
  value = azurerm_resource_group.this.name
}

output "lake_dfs_endpoint" {
  description = "abfss:// base for Spark and Fabric shortcuts"
  value       = azurerm_storage_account.lake.primary_dfs_endpoint
}

output "key_vault_uri" {
  value = azurerm_key_vault.this.vault_uri
}

output "pipelines_identity_client_id" {
  description = "Client ID the pipelines use to authenticate as the managed identity"
  value       = azurerm_user_assigned_identity.pipelines.client_id
}
