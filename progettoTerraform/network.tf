
#Vnet1
resource "azurerm_virtual_network" "vnet1" {
  name                = "vnet1"
  location            = azurerm_resource_group.rg1.location
  resource_group_name = azurerm_resource_group.rg1.name
  address_space       = ["10.0.0.0/16"]
}

#Subnet1 Vnet1
resource "azurerm_subnet" "vnet1_subnet1" {
  name                 = "subnet1"
  resource_group_name  = azurerm_resource_group.rg1.name
  virtual_network_name = azurerm_virtual_network.vnet1.name
  address_prefixes     = ["10.0.1.0/24"]
}

#Subnet2 Vnet1
resource "azurerm_subnet" "vnet1_subnet2" {
  name                 = "subnet2"
  resource_group_name  = azurerm_resource_group.rg1.name
  virtual_network_name = azurerm_virtual_network.vnet1.name
  address_prefixes     = ["10.0.2.0/24"]
}

#Vnet2
resource "azurerm_virtual_network" "vnet2" {
  name                = "vnet2"
  location            = azurerm_resource_group.rg2.location
  resource_group_name = azurerm_resource_group.rg2.name
  address_space       = ["10.1.0.0/16"]
}

#Subnet1 Vnet2
resource "azurerm_subnet" "vnet2_subnet1" {
  name                 = "subnet1"
  resource_group_name  = azurerm_resource_group.rg2.name
  virtual_network_name = azurerm_virtual_network.vnet2.name
  address_prefixes     = ["10.1.1.0/24"]
}

#Subnet2 Vnet2
resource "azurerm_subnet" "vnet2_subnet2" {
  name                 = "subnet2"
  resource_group_name  = azurerm_resource_group.rg2.name
  virtual_network_name = azurerm_virtual_network.vnet2.name
  address_prefixes     = ["10.1.2.0/24"]
}

#NSG Resource Group 1
resource "azurerm_network_security_group" "nsg1" {
  name                = "nsg1"
  location            = azurerm_resource_group.rg1.location
  resource_group_name = azurerm_resource_group.rg1.name
}

#NSG Resource Group 1 Rule
#Inboud
resource "azurerm_network_security_rule" "nsg1_inboud_rule" {
  name                        = "allow-VNet-Inbound"
  priority                    = 100
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "*"
  source_address_prefix       = "VirtualNetwork"
  destination_address_prefix  = "*"
  source_port_range           = "*"
  destination_port_range      = "*"
  resource_group_name         = azurerm_resource_group.rg1.name
  network_security_group_name = azurerm_network_security_group.nsg1.name
}

#Inboud traffico tcp 22 (port LB)
resource "azurerm_network_security_rule" "allow_ssh_internet" {
  name                        = "allow-ssh-from-internet"
  priority                    = 200
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_address_prefix       = "*"
  destination_address_prefix  = "*"
  source_port_range           = "*"
  destination_port_range      = 22
  resource_group_name         = azurerm_resource_group.rg1.name
  network_security_group_name = azurerm_network_security_group.nsg1.name
}

# OUTBOUND: traffico verso altre VNet
resource "azurerm_network_security_rule" "nsg1_outbound_vnet" {
  name                        = "Allow-VNet-Outbound"
  priority                    = 101
  direction                   = "Outbound"
  access                      = "Allow"
  protocol                    = "*"
  source_address_prefix       = "*"
  destination_address_prefix  = "VirtualNetwork"
  source_port_range           = "*"
  destination_port_range      = "*"
  resource_group_name         = azurerm_resource_group.rg1.name
  network_security_group_name = azurerm_network_security_group.nsg1.name
}


#NSG Resource Group 2
resource "azurerm_network_security_group" "nsg2" {
  name                = "nsg2"
  location            = azurerm_resource_group.rg2.location
  resource_group_name = azurerm_resource_group.rg2.name
}

#NSG Resource Group 2 Inbound Rule
resource "azurerm_network_security_rule" "nsg2_inbound_vnet" {
  name                        = "Allow-VNet-Inbound"
  priority                    = 100
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "*"
  source_address_prefix       = "VirtualNetwork"
  destination_address_prefix  = "*"
  source_port_range           = "*"
  destination_port_range      = "*"
  resource_group_name         = azurerm_resource_group.rg2.name
  network_security_group_name = azurerm_network_security_group.nsg2.name
}

#NSG Resource Group 2 Outbound Rule
resource "azurerm_network_security_rule" "nsg2_outbound_vnet" {
  name                        = "Allow-VNet-Outbound"
  priority                    = 101
  direction                   = "Outbound"
  access                      = "Allow"
  protocol                    = "*"
  source_port_range           = "*"
  destination_port_range      = "*"
  source_address_prefix       = "*"
  destination_address_prefix  = "VirtualNetwork"
  resource_group_name         = azurerm_resource_group.rg2.name
  network_security_group_name = azurerm_network_security_group.nsg2.name
}



resource "azurerm_subnet_network_security_group_association" "subnet1_NSG1" {
  subnet_id                 = azurerm_subnet.vnet1_subnet1.id
  network_security_group_id = azurerm_network_security_group.nsg1.id
}

resource "azurerm_subnet_network_security_group_association" "subnet2_NSG1" {
  subnet_id                 = azurerm_subnet.vnet1_subnet2.id
  network_security_group_id = azurerm_network_security_group.nsg1.id
}

resource "azurerm_subnet_network_security_group_association" "subnet1_NSG2" {
  subnet_id                 = azurerm_subnet.vnet2_subnet1.id
  network_security_group_id = azurerm_network_security_group.nsg2.id
}

resource "azurerm_subnet_network_security_group_association" "subnet2_NSG2" {
  subnet_id                 = azurerm_subnet.vnet2_subnet2.id
  network_security_group_id = azurerm_network_security_group.nsg2.id
}

resource "azurerm_virtual_network_peering" "peering1to2" {
  name                         = "peer1to2"
  resource_group_name          = azurerm_resource_group.rg1.name
  virtual_network_name         = azurerm_virtual_network.vnet1.name
  remote_virtual_network_id    = azurerm_virtual_network.vnet2.id
  allow_virtual_network_access = true
}

resource "azurerm_virtual_network_peering" "peering2to1" {
  name                         = "peer2to1"
  resource_group_name          = azurerm_resource_group.rg2.name
  virtual_network_name         = azurerm_virtual_network.vnet2.name
  remote_virtual_network_id    = azurerm_virtual_network.vnet1.id
  allow_virtual_network_access = true
}

#Creazione dell'Ip pubblico per il Load Balancer
resource "azurerm_public_ip" "publicIP_for_LB" {
  name                = "PublicIPForLB"
  location            = azurerm_resource_group.rg1.location
  resource_group_name = azurerm_resource_group.rg1.name
  allocation_method   = "Static"
}

#Creazione Load Balancer
resource "azurerm_lb" "lb" {
  name                = "TestLoadBalancer"
  location            = azurerm_resource_group.rg1.location
  resource_group_name = azurerm_resource_group.rg1.name


  frontend_ip_configuration {
    name                 = "PublicIPAddress"
    public_ip_address_id = azurerm_public_ip.publicIP_for_LB.id
  }
}

#Regole del NAT RDP su Windows
resource "azurerm_lb_nat_rule" "rdp" {
  resource_group_name            = azurerm_resource_group.rg1.name
  loadbalancer_id                = azurerm_lb.lb.id
  name                           = "RDPAccess"
  protocol                       = "Tcp"
  frontend_port                  = 43435
  backend_port                   = 3389
  frontend_ip_configuration_name = "PublicIPAddress"
}

#Regole del NAT SSH su Linux
resource "azurerm_lb_nat_rule" "ssh" {
  resource_group_name            = azurerm_resource_group.rg1.name
  loadbalancer_id                = azurerm_lb.lb.id
  name                           = "SSHAccess"
  protocol                       = "Tcp"
  frontend_port                  = 43434
  backend_port                   = 22
  frontend_ip_configuration_name = "PublicIPAddress"
}

#Associazione della NAT rule al NIC della macchina Linux
resource "azurerm_network_interface_nat_rule_association" "ssh_assoc" {
  network_interface_id  = azurerm_network_interface.nic1.id
  ip_configuration_name = "internal" #nome del NIC
  nat_rule_id           = azurerm_lb_nat_rule.ssh.id
}

#Associazione della NAT rule al NIC della macchina Windows che non abbiamo
/* resource "azurerm_network_interface_nat_rule_association" "rdp_assoc" {
  network_interface_id  = azurerm_network_interface.vm_windows_nic.id
  ip_configuration_name = "ipconfig1"
  nat_rule_id           = azurerm_lb_nat_rule.rdp.id
} */