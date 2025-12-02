# Resource Groups
output "rg1_name" {
  description = "Nome del Resource Group 1"
  value       = azurerm_resource_group.rg1.name
}

output "rg2_name" {
  description = "Nome del Resource Group 2"
  value       = azurerm_resource_group.rg2.name
}

output "rg_monitoring_name" {
  description = "Nome del Resource Group per il monitoring"
  value       = azurerm_resource_group.rg-monitoring.name
}


# DNS Zone

output "private_dns_zone_name" {
  description = "Nome della Private DNS Zone"
  value       = azurerm_private_dns_zone.dns_zone.name
}

output "private_dns_zone_id" {
  description = "ID della Private DNS Zone"
  value       = azurerm_private_dns_zone.dns_zone.id
}


# VNet e Subnet

output "vnet1_id" {
  description = "ID della VNet1"
  value       = azurerm_virtual_network.vnet1.id
}

output "vnet2_id" {
  description = "ID della VNet2"
  value       = azurerm_virtual_network.vnet2.id
}

output "vnet1_subnets" {
  description = "Lista delle subnet di VNet1"
  value       = [azurerm_subnet.vnet1_subnet1.id, azurerm_subnet.vnet1_subnet2.id]
}

output "vnet2_subnets" {
  description = "Lista delle subnet di VNet2"
  value       = [azurerm_subnet.vnet2_subnet1.id, azurerm_subnet.vnet2_subnet2.id]
}


# NSG

output "nsg1_id" {
  description = "ID del Network Security Group nsg1"
  value       = azurerm_network_security_group.nsg1.id
}

output "nsg2_id" {
  description = "ID del Network Security Group nsg2"
  value       = azurerm_network_security_group.nsg2.id
}


# Peering

output "peering1to2_id" {
  description = "ID del peering da vnet1 a vnet2"
  value       = azurerm_virtual_network_peering.peering1to2.id
}

output "peering2to1_id" {
  description = "ID del peering da vnet2 a vnet1"
  value       = azurerm_virtual_network_peering.peering2to1.id
}


# Load Balancer e Public IP

output "public_ip_for_lb" {
  description = "Indirizzo IP pubblico del Load Balancer"
  value       = azurerm_public_ip.publicIP_for_LB.ip_address
}

output "lb_id" {
  description = "ID del Load Balancer"
  value       = azurerm_lb.lb.id
}

output "lb_frontend_ip_config" {
  description = "Nome della configurazione IP frontend del Load Balancer"
  value       = azurerm_lb.lb.frontend_ip_configuration[0].name
}

output "nat_rule_rdp_id" {
  description = "ID della NAT rule per RDP"
  value       = azurerm_lb_nat_rule.rdp.id
}

output "nat_rule_ssh_id" {
  description = "ID della NAT rule per SSH"
  value       = azurerm_lb_nat_rule.ssh.id
}


# Storage Accounts

output "storageaccount1_name" {
  description = "Nome dello Storage Account 1"
  value       = azurerm_storage_account.storageaccount1.name
}

output "storageaccount1_primary_blob_endpoint" {
  description = "Endpoint Blob primario dello Storage Account 1"
  value       = azurerm_storage_account.storageaccount1.primary_blob_endpoint
}

output "storageaccount2_name" {
  description = "Nome dello Storage Account 2"
  value       = azurerm_storage_account.storageaccount2.name
}

output "storageaccount2_primary_blob_endpoint" {
  description = "Endpoint Blob primario dello Storage Account 2"
  value       = azurerm_storage_account.storageaccount2.primary_blob_endpoint
}


# Log Analytics e Monitoring

output "log_analytics_workspace_name" {
  description = "Nome del Log Analytics Workspace"
  value       = azurerm_log_analytics_workspace.law.name
}

output "dcr_vm_id" {
  description = "ID della Data Collection Rule per VM"
  value       = azurerm_monitor_data_collection_rule.dcr_vm.id
}

output "dcr_vm_association_id" {
  description = "ID dell'associazione tra DCR e VM"
  value       = azurerm_monitor_data_collection_rule_association.vm_assoc.id
}

output "nsg_diagnostic_setting_id" {
  description = "ID delle Diagnostic Settings per NSG"
  value       = azurerm_monitor_diagnostic_setting.nsg_logs.id
}

output "vnet_diagnostic_setting_id" {
  description = "ID delle Diagnostic Settings per VNet"
  value       = azurerm_monitor_diagnostic_setting.vnet_logs.id
}


# VM e NIC

output "nic1_private_ip" {
  description = "Indirizzo IP privato della NIC1"
  value       = azurerm_network_interface.nic1.ip_configuration[0].private_ip_address
}

output "nic2_private_ip" {
  description = "Indirizzo IP privato della NIC2"
  value       = azurerm_network_interface.nic2.ip_configuration[0].private_ip_address
}

output "vm1_id" {
  description = "ID della Virtual Machine vm1"
  value       = azurerm_virtual_machine.vm1.id
}

output "vm2_id" {
  description = "ID della Virtual Machine vm2"
  value       = azurerm_virtual_machine.vm2.id
}

output "vm_private_ips" {
  description = "Lista degli IP privati delle VM"
  value = [
    azurerm_network_interface.nic1.ip_configuration[0].private_ip_address,
    azurerm_network_interface.nic2.ip_configuration[0].private_ip_address
  ]
}

