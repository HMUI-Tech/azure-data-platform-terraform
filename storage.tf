# Data lake (ADLS Gen2) with one container per medallion layer.
resource "azurerm_storage_account" "lake" {
  #checkov:skip=CKV2_AZURE_33:Private endpoints need a VNet and private DNS; IP allow-listing is used instead (docs/design.md)
  #checkov:skip=CKV_AZURE_59:Public endpoint is on but default_action = Deny; only allow-listed IPs and trusted Azure services get in
  #checkov:skip=CKV2_AZURE_1:Microsoft-managed keys plus infrastructure (double) encryption; CMK adds key-rotation operations not needed here
  #checkov:skip=CKV_AZURE_33:No queues are used in this account
  #checkov:skip=CKV_AZURE_206:ZRS chosen on purpose (zone redundancy, data stays in one region); this check wants geo-replication
  name                     = "st${var.project}${var.environment}${random_string.suffix.result}"
  resource_group_name      = azurerm_resource_group.this.name
  location                 = azurerm_resource_group.this.location
  account_tier             = "Standard"
  account_kind             = "StorageV2"
  account_replication_type = "ZRS" # survives a zone outage; GRS if cross-region recovery is required
  is_hns_enabled           = true  # hierarchical namespace = ADLS Gen2

  min_tls_version                   = "TLS1_2"
  https_traffic_only_enabled        = true
  shared_access_key_enabled         = false # Entra ID only, no account keys
  local_user_enabled                = false # no SFTP/local users
  allow_nested_items_to_be_public   = false
  infrastructure_encryption_enabled = true
  public_network_access_enabled     = true # restricted by network_rules below

  network_rules {
    default_action = "Deny"
    bypass         = ["AzureServices"]
    ip_rules       = var.allowed_ip_ranges
  }

  blob_properties {
    delete_retention_policy {
      days = 14
    }
    container_delete_retention_policy {
      days = 14
    }
  }

  tags = local.tags
}

resource "azurerm_storage_container" "layer" {
  #checkov:skip=CKV2_AZURE_21:Blob read/write/delete logging is enabled via azurerm_monitor_diagnostic_setting.lake_blobs
  for_each              = toset(local.layers)
  name                  = each.key
  storage_account_id    = azurerm_storage_account.lake.id
  container_access_type = "private"
}
