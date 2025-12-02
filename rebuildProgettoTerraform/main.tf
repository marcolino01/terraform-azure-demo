module "resource_group_1" {
  source  = "Azure/avm-res-resources-resourcegroup/azurerm"
  version = "0.2.1"
  name = var.rg_name1
  location = var.location
}

module "resource_group_2" {
  source  = "Azure/avm-res-resources-resourcegroup/azurerm"
  version = "0.2.1"
  name = var.rg_name2
  location = var.location
}

module "naming" {
  source  = "Azure/naming/azurerm"
  version = "0.4.2"
}

