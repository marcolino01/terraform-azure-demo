module "vm_linux" {
  source  = "Azure/avm-res-compute-virtualmachine/azurerm"
  version = "0.20.0"

  name                = "${module.naming.virtual_machine.name_unique}-1"
  location            = var.location
  resource_group_name = module.resource_group_1.name

  # 1. SPECIFICA DELL'IMMAGINE LINUX (Ubuntu 22.04)
  os_type = "linux"
  source_image_reference = {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts"
    version   = "latest"
  }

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
      
      # 2. COLLEGAMENTO ALLA NAT RULE DEL LOAD BALANCER
      load_balancer_nat_rule_ips_configuration_associations = {
        rdp_association = {
          nat_rule_resource_id = module.loadbalancer.azurerm_lb_nat_rule["RDPAccess"].id
        }
      }
    }
  }

  zone           = "1"
  admin_username = "azureuser"
  admin_password = "Password123!"
  sku_size       = "Standard_B2s"

  # 3. SCRIPT PER INSTALLARE GUI, XRDP E INTUNE PORTAL
  extensions = {
    setup_intune_gui = {
      name                 = "install-gui-and-intune"
      publisher            = "Microsoft.Azure.Extensions"
      type                 = "CustomScript"
      type_handler_version = "2.1"
      settings = jsonencode({
        "commandToExecute" = "bash -c 'sudo apt-get update && sudo DEBIAN_FRONTEND=noninteractive apt-get install -y xfce4 xfce4-goodies xrdp && sudo adduser xrdp ssl-cert && echo xfce4-session > /home/azureuser/.xsession && sudo systemctl enable xrdp && sudo systemctl start xrdp && curl -sSL https://packages.microsoft.com/config/ubuntu/22.04/packages-microsoft-prod.deb -o /tmp/packages-microsoft-prod.deb && sudo dpkg -i /tmp/packages-microsoft-prod.deb && sudo apt-get update && sudo apt-get install -y intune-portal'"
      })
    }
  }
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