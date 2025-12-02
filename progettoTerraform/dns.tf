#DNS
resource "azurerm_private_dns_zone" "dns_zone" {
  name                = "corp.internal"
  resource_group_name = azurerm_resource_group.rg1.name
}

#Link alla vnet
resource "azurerm_private_dns_zone_virtual_network_link" "link_vnet1" {
  name                  = "link-vnet1"
  resource_group_name   = azurerm_resource_group.rg1.name # stesso gruppo di risorse della DNS
  private_dns_zone_name = azurerm_private_dns_zone.dns_zone.name
  virtual_network_id    = azurerm_virtual_network.vnet1.id
  registration_enabled  = true #abilito l'autoregistrazione
}

resource "azurerm_private_dns_zone_virtual_network_link" "link_vnet2" {
  name                  = "link-vnet2"
  resource_group_name   = azurerm_resource_group.rg1.name
  private_dns_zone_name = azurerm_private_dns_zone.dns_zone.name
  virtual_network_id    = azurerm_virtual_network.vnet2.id
  registration_enabled  = true
}