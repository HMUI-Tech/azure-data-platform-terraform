# Least privilege: each principal gets exactly the data-plane role it needs, at the narrowest scope.

# Pipelines read and write every layer.
resource "azurerm_role_assignment" "pipelines_lake_write" {
  for_each             = toset(local.layers)
  scope                = azurerm_storage_container.layer[each.key].id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = azurerm_user_assigned_identity.pipelines.principal_id
  principal_type       = "ServicePrincipal"
}

# Pipelines read secrets; they cannot create or change them.
resource "azurerm_role_assignment" "pipelines_kv_read" {
  scope                = azurerm_key_vault.this.id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = azurerm_user_assigned_identity.pipelines.principal_id
  principal_type       = "ServicePrincipal"
}

# Analysts read the curated (gold) layer only. Raw data stays with the platform.
resource "azurerm_role_assignment" "readers_gold" {
  scope                = azurerm_storage_container.layer["gold"].id
  role_definition_name = "Storage Blob Data Reader"
  principal_id         = var.data_readers_group_object_id
  principal_type       = "Group"
}

# Whoever runs Terraform manages secrets (to seed them), nothing more on the data plane.
resource "azurerm_role_assignment" "deployer_kv_secrets" {
  scope                = azurerm_key_vault.this.id
  role_definition_name = "Key Vault Secrets Officer"
  principal_id         = data.azurerm_client_config.current.object_id
}
