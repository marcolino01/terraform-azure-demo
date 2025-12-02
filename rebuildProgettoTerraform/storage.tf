resource "random_string" "suffix1" {                                #posso aggiungere un for each qui per evitare di duplicare le risorse   for_each = { storage1 = var.rg_name storage2 = var.rg_name2}
  length  = 6
  special = false
  upper   = false
}


resource "random_string" "suffix2" {
  length  = 6
  special = false
  upper   = false
}


#modulo storage
module "storageaccount1" {                                  #posso aggiungere un for each qui per evitare di duplicare le risorse   for_each = { storage1 = var.rg_name storage2 = var.rg_name2}
  source  = "Azure/avm-res-storage-storageaccount/azurerm"
  version = "0.6.7"
  name = "${module.naming.storage_account.name_unique}${random_string.suffix1.result}"
  location            = var.location
  resource_group_name = module.resource_group_1.name
  account_kind             = "StorageV2"
  account_tier             = "Standard"
  account_replication_type = "ZRS"
  shared_access_key_enabled = true

}


module "storageaccount2" {
  source  = "Azure/avm-res-storage-storageaccount/azurerm"
  version = "0.6.7"
  name = "${module.naming.storage_account.name_unique}${random_string.suffix2.result}"
  location            = var.location
  resource_group_name = module.resource_group_2.name
  account_kind             = "StorageV2"
  account_tier             = "Standard"
  account_replication_type = "ZRS"  
  shared_access_key_enabled = true
 

}
