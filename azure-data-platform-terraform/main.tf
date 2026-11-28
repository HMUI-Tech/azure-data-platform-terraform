locals {
  name   = "${var.project}-${var.environment}"
  layers = ["bronze", "silver", "gold"]
  tags = {
    project     = var.project
    environment = var.environment
    managed_by  = "terraform"
  }
}

resource "random_string" "suffix" {
  length  = 5
  special = false
  upper   = false
}

resource "azurerm_resource_group" "this" {
  name     = "rg-${local.name}"
  location = var.location
  tags     = local.tags
}

# Identity that pipelines and notebooks run as. No secrets to rotate.
resource "azurerm_user_assigned_identity" "pipelines" {
  name                = "id-${local.name}-pipelines"
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name
  tags                = local.tags
}
