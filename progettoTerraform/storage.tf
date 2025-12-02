# Genera un numero casuale tra 1000 e 9999
resource "random_integer" "suffix" {
  min = 1000
  max = 9999
}

# Genera un numero casuale tra 1000 e 9999
resource "random_integer" "suffix2" {
  min = 1000
  max = 9999
}



resource "azurerm_storage_account" "storageaccount1" {
  name                     = "storagetf${random_integer.suffix.result}"
  resource_group_name      = azurerm_resource_group.rg1.name
  location                 = azurerm_resource_group.rg1.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
}

resource "azurerm_storage_account" "storageaccount2" {
  name                     = "storagetf2${random_integer.suffix2.result}"
  resource_group_name      = azurerm_resource_group.rg2.name
  location                 = azurerm_resource_group.rg2.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
}
