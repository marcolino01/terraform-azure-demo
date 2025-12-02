module "vm_linux" {
  source  = "Azure/avm-res-compute-virtualmachine/azurerm"
  version = "0.20.0"

  name                = module.naming.virtual_machine.name_unique
  location            = var.location
  resource_group_name = module.resource_group_1.name

  network_interfaces = {
    nic1 = {
      name = "${module.naming.virtual_machine.name_unique}-nic1"
      ip_configurations = {
        ipconfig1 = {
          name                          = "${module.naming.network_interface.name_unique}-ipconfig1"
          private_ip_subnet_resource_id = module.virtualnetwork.subnets["subnet1"].resource_id
        }
      }
      primary = true
    }
  }

  zone           = "1"
  admin_username = "azureuser"
  admin_password = "Password123!"
  sku_size       = "Standard_B2s"

}


module "vm_linux2" {
  source  = "Azure/avm-res-compute-virtualmachine/azurerm"
  version = "0.20.0"

  name                = "${module.naming.virtual_machine.name_unique}-vm2"
  location            = var.location
  resource_group_name = module.resource_group_2.name

  network_interfaces = {
    nic1 = {
      name = "${module.naming.virtual_machine.name_unique}-vm2-nic1"
      ip_configurations = {
        ipconfig1 = {
          name                          = "${module.naming.network_interface.name_unique}-ipconfig1"
          private_ip_subnet_resource_id = module.virtualnetwork2.subnets["subnet1"].resource_id
        }
      }
      primary = true
    }
  }

  zone           = "1"
  admin_username = "azureuser"
  admin_password = "Password123!"
  sku_size       = "Standard_B2s"

}



