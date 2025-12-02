#resource group 
module "resource_group_monitoring" {
  source  = "Azure/avm-res-resources-resourcegroup/azurerm"
  version = "0.2.1"
  name = var.rg_monitoring
  location = var.location
}

#Log-Analytics
module "log-analytics-workspace" {
  source  = "Azure/avm-res-operationalinsights-workspace/azurerm"
  version = "0.4.2"
  location = var.location
  resource_group_name = module.resource_group_monitoring.name
  name = "log-analystics-wk"

  log_analytics_workspace_retention_in_days = 30
  log_analytics_workspace_sku               = "PerGB2018"
}