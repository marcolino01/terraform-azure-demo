provider "azurerm" {
  features {}
  subscription_id = "ca142bd8-89e9-4e09-84af-8585222827ff"
}

resource "azurerm_virtual_network" "vnet" {
  name                = "vnet-westeurope"
  resource_group_name = "NetworkWatcherRG"
  location            = "westeurope"
  address_space       = ["172.16.0.0/16"] # placeholder, aggiorna dopo l'import
}

resource "azurerm_subnet" "snet-westeurope-1" {
  name                 = "snet-westeurope-1"
  resource_group_name  = "NetworkWatcherRG"
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = ["172.16.0.0/24"]
}



resource "azurerm_network_security_group" "nsg" {
  name                = "vmImport-nsg"
  resource_group_name = "NetworkWatcherRG"
  location            = "westeurope"

  security_rule {
    name                       = "SSH"
    priority                   = 300
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
}

resource "azurerm_public_ip" "pip" {
  name                = "vmImport-ip"
  resource_group_name = "NetworkWatcherRG"
  location            = "westeurope"

  allocation_method   = "Static"   # oppure "Dynamic"
  sku                 = "Standard"    # oppure "Standard"
}

resource "azurerm_network_interface" "nic" {
  name                = "vmimport806_z2"     
  location            = "westeurope"            
  resource_group_name = "NetworkWatcherRG"      
  
  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.snet-westeurope-1.id
    private_ip_address_allocation = "Static"
    private_ip_address            = "172.16.0.4"
    public_ip_address_id          = azurerm_public_ip.pip.id
   }
}

resource "azurerm_managed_disk" "os_disk" {
  name                 = "vmImport_disk1_1d2c26911bb24a9a8c71c591d28b8414"
  location             = "westeurope"
  resource_group_name  = "NETWORKWATCHERRG"
  storage_account_type = "Premium_LRS"   # Premium SSD LRS
  create_option        = "Import"        # perché stai importando un disco esistente
  disk_size_gb         = 30              # dimensione del disco
  zone                 = "2"             # availability zone
}

resource "azurerm_linux_virtual_machine" "vmImport" {
  name                = "vmImport"
  resource_group_name = "NetworkWatcherRG"
  location            = "westeurope"
  size                = "Standard_B1s"
  zone                = "2"

  admin_username      = "azureuser"   # aggiorna con il tuo utente reale

  network_interface_ids = [
    azurerm_network_interface.nic.id
  ]

  os_disk {
    name                 = azurerm_managed_disk.os_disk.name
    caching              = "ReadWrite"
    storage_account_type = "Premium_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "24_04-lts"
    version   = "latest"
  }

  admin_ssh_key {
    username   = "azureuser"
    public_key = file("~/.ssh/id_rsa.pub") # aggiorna con il percorso della tua chiave
  }
}

resource "azurerm_ssh_public_key" "key_123" {
  name                = "key_123"
  resource_group_name = "NetworkWatcherRG"
  location            = "westeurope"
  public_key          = file("~/.ssh/id_rsa.pub") # percorso al tuo file .pub
}

resource "azurerm_network_watcher" "nw_westeurope" {
  name                = "NetworkWatcher_westeurope"
  location            = "westeurope"
  resource_group_name = "NetworkWatcherRG"
}
