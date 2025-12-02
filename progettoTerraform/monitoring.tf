resource "azurerm_resource_group" "rg-monitoring" {
  name     = "rg-monitoring"
  location = var.location
}

#Log-Analytics Workspace
resource "azurerm_log_analytics_workspace" "law" {
  name                = "law-monitoring-central"
  location            = azurerm_resource_group.rg-monitoring.location
  resource_group_name = azurerm_resource_group.rg-monitoring.name
  sku                 = "PerGB2018"
  retention_in_days   = 30
}

// Data Collection Rule per VM
resource "azurerm_monitor_data_collection_rule" "dcr_vm" {
  name                = "vm-dcr"
  location            = azurerm_resource_group.rg-monitoring.location
  resource_group_name = azurerm_resource_group.rg-monitoring.name

  destinations {
    log_analytics {
      name                  = "to-law"
      workspace_resource_id = azurerm_log_analytics_workspace.law.id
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
  target_resource_id      = azurerm_virtual_machine.vm1.id
  data_collection_rule_id = azurerm_monitor_data_collection_rule.dcr_vm.id


}

// Diagnostic Settings per NSG
resource "azurerm_monitor_diagnostic_setting" "nsg_logs" {
  name                       = "nsg-logs"
  target_resource_id         = azurerm_network_security_group.nsg1.id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.law.id

  enabled_log {
    category = "NetworkSecurityGroupEvent"
  }

}

// Diagnostic Settings per VNet
resource "azurerm_monitor_diagnostic_setting" "vnet_logs" {
  name                       = "vnet-logs"
  target_resource_id         = azurerm_virtual_network.vnet1.id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.law.id

  enabled_metric {
    category = "AllMetrics"
  }
}


# Action Group per notifiche
resource "azurerm_monitor_action_group" "main" {
  name                = "ag-monitoring"
  resource_group_name = azurerm_resource_group.rg-monitoring.name
  short_name          = "agmon"

  email_receiver {
    name          = "marco_alert_email"
    email_address = "diciccomarco2001@gmail.com"
  }
}

# Metric Alert sulla CPU della VM
resource "azurerm_monitor_metric_alert" "cpu_alert" {
  name                = "cpu-high-alert"
  resource_group_name = azurerm_resource_group.rg-monitoring.name
  scopes              = [azurerm_virtual_machine.vm1.id] # la VM da monitorare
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
  resource_group_name = azurerm_resource_group.rg-monitoring.name
  location            = azurerm_resource_group.rg-monitoring.location

  description = "Alert quando ci sono più di 5 login SSH falliti in 5 minuti"
  severity    = 2
  enabled     = true

  # Workspace come sorgente dati
  scopes = [azurerm_log_analytics_workspace.law.id]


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