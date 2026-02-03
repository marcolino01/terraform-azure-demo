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


// Data Collection Rule per VM
resource "azurerm_monitor_data_collection_rule" "dcr_vm" {
  name                = "vm-dcr"
  location            = var.location
  resource_group_name = module.resource_group_monitoring.name

  destinations {
    log_analytics {
      name                  = "to-law"
      workspace_resource_id = module.log-analytics-workspace.resource_id
    }
  }

  data_sources {
    syslog {
      facility_names = ["*"]
      log_levels     = ["*"]
      name           = "syslog-source"
      streams        = ["Microsoft-Syslog"]
    }

    performance_counter {
      streams                       = ["Microsoft-Perf"]
      sampling_frequency_in_seconds = 60
      counter_specifiers = [
        "Processor(*)\\% Processor Time",
        "Memory\\Available MBytes",
        "LogicalDisk(*)\\% Free Space"
      ]
      name = "perf-source"
    }
  }

  data_flow {
    streams      = ["Microsoft-Syslog", "Microsoft-Perf"]
    destinations = ["to-law"]
  }
}


// Associazione DCR -> VM
resource "azurerm_monitor_data_collection_rule_association" "vm_assoc" {
  name                    = "vm-dcr-assoc"
  target_resource_id      = module.vm_linux.resource_id
  data_collection_rule_id = azurerm_monitor_data_collection_rule.dcr_vm.id


}

// Diagnostic Settings per NSG
resource "azurerm_monitor_diagnostic_setting" "nsg_logs" {
  name                       = "nsg-logs"
  target_resource_id         = module.networksecuritygroup1.resource_id
  log_analytics_workspace_id = module.log-analytics-workspace.resource_id

  enabled_log {
    category = "NetworkSecurityGroupEvent"
  }

}

// Diagnostic Settings per VNet
resource "azurerm_monitor_diagnostic_setting" "vnet_logs" {
  name                       = "vnet-logs"
  target_resource_id         = module.virtualnetwork.resource_id
  log_analytics_workspace_id = module.log-analytics-workspace.resource_id

  enabled_metric {
    category = "AllMetrics"
  }
}


# Action Group per notifiche
resource "azurerm_monitor_action_group" "main" {
  name                = "ag-monitoring"
  resource_group_name = module.resource_group_monitoring.name
  short_name          = "agmon"

  email_receiver {
    name          = "marco_alert_email"
    email_address = "diciccomarco2001@gmail.com"
  }
}

# Metric Alert sulla CPU della VM
resource "azurerm_monitor_metric_alert" "cpu_alert" {
  name                = "cpu-high-alert"
  resource_group_name = module.resource_group_monitoring.name
  scopes              = [module.vm_linux.resource_id] # la VM da monitorare
  frequency           = "PT5M"
  window_size         = "PT5M"
  description         = "Alert quando la CPU > 80%"

  criteria {
    metric_namespace = "Microsoft.Compute/virtualMachines"
    metric_name      = "Percentage CPU"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = 80
    
  }

  action {
    action_group_id = azurerm_monitor_action_group.main.id
  }
}

resource "azurerm_monitor_scheduled_query_rules_alert_v2" "failed_logins_alert" {
  name                = "failed-logins-alert"
  resource_group_name = module.resource_group_monitoring.name
  location            = var.location

  description = "Alert quando ci sono più di 5 login SSH falliti in 5 minuti"
  severity    = 2
  enabled     = true

  # Workspace come sorgente dati
  scopes = [module.log-analytics-workspace.resource_id]


  evaluation_frequency = "PT5M"
  window_duration      = "PT5M"

  criteria {
    query = <<-QUERY
      Syslog
      | where Facility == "auth"
      | where ProcessName == "sshd"
      | where SyslogMessage contains "Failed password"
      | summarize FailedLogins = count() by bin(TimeGenerated, 5m), HostName
      | where FailedLogins > 5
    QUERY

    time_aggregation_method = "Count" # <-- attributo obbligatorio
    operator                = "GreaterThan"
    threshold               = 5
  }

  action {
    action_groups = [azurerm_monitor_action_group.main.id]
  }
}