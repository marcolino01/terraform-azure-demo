#Resource Group 1
resource "azurerm_resource_group" "rg1" {
  name     = "myresourcegroup1"
  location = var.location
}

#Resource Group 2
resource "azurerm_resource_group" "rg2" {
  name     = "myresourcegroup2"
  location = var.location
}
