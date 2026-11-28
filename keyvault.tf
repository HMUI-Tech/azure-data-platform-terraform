data "azurerm_client_config" "current" {}

# Secrets for source systems (API tokens, database passwords). Access via Azure RBAC, not access policies.
resource "azurerm_key_vault" "this" {
  #checkov:skip=CKV2_AZURE_32:Private endpoints need a VNet and private DNS; IP allow-listing is used instead (docs/design.md)
  #checkov:skip=CKV_AZURE_189:Public endpoint is on but default_action = Deny; only allow-listed IPs and trusted Azure services get in
  name                          = "kv-${local.name}-${random_string.suffix.result}"
  location                      = azurerm_resource_group.this.location
  resource_group_name           = azurerm_resource_group.this.name
  tenant_id                     = data.azurerm_client_config.current.tenant_id
  sku_name                      = "standard"
  enable_rbac_authorization     = true
  purge_protection_enabled      = true
  soft_delete_retention_days    = 90
  public_network_access_enabled = true # restricted by network_acls below

  network_acls {
    default_action = "Deny"
    bypass         = "AzureServices"
    ip_rules       = var.allowed_ip_ranges
  }

  tags = local.tags
}
