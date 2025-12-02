resource "random_string" "suffix_net1" {
  length  = 6
  special = false
  upper   = false
}

resource "random_string" "suffix_net2" {
  length  = 6
  special = false
  upper   = false
}


module "virtualnetwork" {
  source  = "Azure/avm-res-network-virtualnetwork/azurerm"
  version = "0.16.0"
  name       = "${module.naming.virtual_network.name_unique}${random_string.suffix_net1.result}"
  location = var.location
  parent_id = module.resource_group_1.resource_id
  address_space = ["10.1.0.0/16"]

   subnets = {
    subnet1 = {
      name             = "subnet1"
      address_prefixes = ["10.1.1.0/24"]
    }
    subnet2 = {
      name             = "subnet2"
      address_prefixes = ["10.1.2.0/24"]
    }
  }
}


module "virtualnetwork2" {
  source  = "Azure/avm-res-network-virtualnetwork/azurerm"
  version = "0.16.0"
  name       = "${module.naming.virtual_network.name_unique}${random_string.suffix_net2.result}"
  location = var.location
  parent_id = module.resource_group_2.resource_id
  address_space = ["10.0.0.0/16"]

   subnets = {
    subnet1 = {
      name             = "subnet1"
      address_prefixes = ["10.0.1.0/24"]
    }
    subnet2 = {
      name             = "subnet2"
      address_prefixes = ["10.0.2.0/24"]
    }
  }
}

#peering
module "peering" {
  source  = "Azure/avm-res-network-virtualnetwork/azurerm//modules/peering"
  version = "0.16.0"
  parent_id = module.virtualnetwork.resource_id
  remote_virtual_network_id = module.virtualnetwork2.resource_id
  name = "vnet1-to-vnet2"
  allow_forwarded_traffic      = true
  allow_gateway_transit        = true
  allow_virtual_network_access = true
  use_remote_gateways          = false

#permetto lo scambio di traffico anche all'altro verso
  create_reverse_peering               = true
  reverse_name                         = "vnet2-to-vnet1"
  reverse_allow_forwarded_traffic      = true      
  reverse_allow_gateway_transit        = true      
  reverse_allow_virtual_network_access = true      
  reverse_use_remote_gateways          = false


}

#Regole per il NSG uso locals in modo da poterla riutilizzare
locals {
  nsg_rules = {
    "rule01" = {
      name                       = "${module.naming.network_security_rule.name_unique}-nsg1"
      access                     = "Deny"
      destination_address_prefix = "*"
      destination_port_range     = "80-88"
      direction                  = "Outbound"
      priority                   = 100
      protocol                   = "Tcp"
      source_address_prefix      = "*"
      source_port_range          = "*"
    }
    "rule02" = {
      name                       = "${module.naming.network_security_rule.name_unique}-nsg2"
      access                     = "Allow"
      destination_address_prefix = "*"
      destination_port_ranges    = ["80", "443"]
      direction                  = "Inbound"
      priority                   = 200
      protocol                   = "Tcp"
      source_address_prefix      = "*"
      source_port_range          = "*"
    }
  }
}

#NSG1
module "networksecuritygroup1" {
  source  = "Azure/avm-res-network-networksecuritygroup/azurerm"
  version = "0.5.0"
  location = var.location
  resource_group_name = module.resource_group_1.name
  name = "${module.naming.network_security_group.name_unique}-nsg1"
  security_rules = local.nsg_rules
}

resource "azurerm_subnet_network_security_group_association" "NSG1-vm1Subnet1" {
  subnet_id                 = module.virtualnetwork.subnets["subnet1"].resource_id
  network_security_group_id = module.networksecuritygroup1.resource_id
}

resource "azurerm_subnet_network_security_group_association" "NSG1-vm1Subnet2" {
  subnet_id                 = module.virtualnetwork.subnets["subnet2"].resource_id
  network_security_group_id = module.networksecuritygroup1.resource_id
}

#NSG2
module "networksecuritygroup2" {
  source  = "Azure/avm-res-network-networksecuritygroup/azurerm"
  version = "0.5.0"
  location = var.location
  resource_group_name = module.resource_group_2.name
  name = "${module.naming.network_security_group.name_unique}-nsg2"
  security_rules = local.nsg_rules
}

resource "azurerm_subnet_network_security_group_association" "NSG1-vm2Subnet1" {
  subnet_id                 = module.virtualnetwork2.subnets["subnet1"].resource_id
  network_security_group_id = module.networksecuritygroup2.resource_id
}

resource "azurerm_subnet_network_security_group_association" "NSG1-vm2Subnet2" {
  subnet_id                 = module.virtualnetwork2.subnets["subnet2"].resource_id
  network_security_group_id = module.networksecuritygroup2.resource_id
}

# Public IP per Load Balancer
module "publicipaddress" {
  source  = "Azure/avm-res-network-publicipaddress/azurerm"
  version = "0.2.0"

  location            = var.location
  name                = module.naming.public_ip.name_unique
  resource_group_name = module.resource_group_1.name
}

# Load Balancer
module "loadbalancer" {
  source  = "Azure/avm-res-network-loadbalancer/azurerm"
  version = "0.4.1"

  resource_group_name = module.resource_group_1.name
  location            = var.location
  name                = "load-balancer"

  frontend_ip_configurations = {
    public = {
      name                 = "lb-frontend"
      public_ip_address_resource_id = module.publicipaddress.resource_id
      zones                         = []
    }
  }
  #nat rules per permettere il traffico verso la porta 22 e 3389
  lb_nat_rules = {
    ssh = {
      name                          = "SSHAccess"
      frontend_ip_configuration_name = "lb-frontend"    
      protocol                      = "Tcp"
      frontend_port                 = 43434
      backend_port                  = 22
    }

    rdp = {
      name                          = "RDPAccess"
      frontend_ip_configuration_name = "lb-frontend"
      protocol                      = "Tcp"
      frontend_port                 = 43435
      backend_port                  = 3389
    }

}

}