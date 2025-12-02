# Provider Azure
provider "azurerm" {
  features {}
  subscription_id = "ca142bd8-89e9-4e09-84af-8585222827ff"
}

# Resource Group
resource "azurerm_resource_group" "rg" {
  name     = "rg-terraform-demo"
  location = var.location
}

# Storage Account
resource "azurerm_storage_account" "storage" {
  name                     = "tfstorageexample123"
  resource_group_name      = azurerm_resource_group.rg.name
  location                 = azurerm_resource_group.rg.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
}