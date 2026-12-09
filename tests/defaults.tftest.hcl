mock_provider "azurerm" {
  mock_resource "azurerm_application_insights" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-app/providers/Microsoft.Insights/components/appsights-app"
    }
  }
}

mock_provider "random" {}

variables {
  name                       = "app"
  environment                = "test"
  location                   = "centralus"
  resource_group_name        = "rg-app"
  log_analytics_workspace_id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-app/providers/Microsoft.OperationalInsights/workspaces/log-app"
}

# Only required inputs: diagnostics are on by default and need a destination,
# so the validation stops the plan with a clear message.
run "required_inputs_only" {
  command = plan

  variables {
    log_analytics_workspace_id = null
  }

  expect_failures = [
    var.diagnostic_setting_enable,
  ]
}

# Every optional input at its default, plus one diagnostics destination.
run "defaults" {
  command = apply

  assert {
    condition     = length(azurerm_application_insights.main) == 1
    error_message = "Application Insights should be created by default."
  }

  assert {
    condition     = azurerm_application_insights.main[0].application_type == "web"
    error_message = "application_type should default to web."
  }

  assert {
    condition     = azurerm_application_insights.main[0].local_authentication_enabled == false
    error_message = "Local (non Entra ID) authentication should be off by default."
  }

  assert {
    condition     = azurerm_application_insights.main[0].internet_ingestion_enabled == false && azurerm_application_insights.main[0].internet_query_enabled == false
    error_message = "Public ingestion and query should be off by default."
  }

  assert {
    condition     = azurerm_application_insights.main[0].daily_data_cap_notifications_enabled == false && azurerm_application_insights.main[0].ip_masking_enabled == false
    error_message = "daily_data_cap_notifications_enabled and ip_masking_enabled should default to false."
  }

  assert {
    condition     = length(azurerm_application_insights_web_test.main) == 2
    error_message = "One web test per default test URL should be created."
  }

  assert {
    condition     = toset([for t in azurerm_application_insights_web_test.main : t.name]) == toset(["google", "github"])
    error_message = "Web test names should come from the test URL host."
  }

  assert {
    condition     = length(azurerm_monitor_diagnostic_setting.main) == 1 && azurerm_monitor_diagnostic_setting.main[0].target_resource_id == azurerm_application_insights.main[0].id
    error_message = "Diagnostic setting should be created for the component."
  }

  assert {
    condition     = azurerm_monitor_diagnostic_setting.main[0].log_analytics_workspace_id == var.log_analytics_workspace_id
    error_message = "Diagnostic setting should send to the given workspace."
  }

  assert {
    condition     = one(azurerm_monitor_diagnostic_setting.main[0].enabled_metric).category == "AllMetrics"
    error_message = "enabled_metric should use metric_category."
  }

  assert {
    condition     = output.app_insights_id == azurerm_application_insights.main[0].id
    error_message = "app_insights_id output should be the component ID."
  }
}

# Arguments that set the azurerm floor (4.78.0) are passed through.
run "floor_arguments" {
  command = plan

  variables {
    daily_data_cap_notifications_enabled = true
    ip_masking_enabled                   = true
    local_authentication_enabled         = true
  }

  assert {
    condition     = azurerm_application_insights.main[0].daily_data_cap_notifications_enabled == true
    error_message = "daily_data_cap_notifications_enabled should be passed to the resource."
  }

  assert {
    condition     = azurerm_application_insights.main[0].ip_masking_enabled == true
    error_message = "ip_masking_enabled should be passed to the resource."
  }

  assert {
    condition     = azurerm_application_insights.main[0].local_authentication_enabled == true
    error_message = "local_authentication_enabled should be passed to the resource."
  }
}

# Shape of examples/basic: no diagnostics destination, diagnostics off.
run "diagnostics_off" {
  command = plan

  variables {
    log_analytics_workspace_id = null
    diagnostic_setting_enable  = false
    web_test_enable            = false
  }

  assert {
    condition     = length(azurerm_application_insights.main) == 1
    error_message = "Application Insights should still be created."
  }

  assert {
    condition     = length(azurerm_application_insights_web_test.main) == 0 && length(random_uuid.test_guids) == 0
    error_message = "No web tests should be created when web_test_enable is false."
  }

  assert {
    condition     = length(azurerm_monitor_diagnostic_setting.main) == 0
    error_message = "No diagnostic setting should be created when diagnostic_setting_enable is false."
  }
}

# A storage account alone is a valid diagnostics destination.
run "diagnostics_to_storage" {
  command = plan

  variables {
    log_analytics_workspace_id = null
    storage_account_id         = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-app/providers/Microsoft.Storage/storageAccounts/stapp"
  }

  assert {
    condition     = length(azurerm_monitor_diagnostic_setting.main) == 1
    error_message = "A storage account alone should be enough to create the diagnostic setting."
  }
}

# Workspace-based component.
run "workspace_based" {
  command = plan

  variables {
    workspace_id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-app/providers/Microsoft.OperationalInsights/workspaces/log-app"
  }

  assert {
    condition     = azurerm_application_insights.main[0].workspace_id == var.workspace_id
    error_message = "The component should be workspace based when workspace_id is set."
  }
}

# Module disabled: nothing is created, outputs are null, no destination needed.
run "disabled" {
  command = plan

  variables {
    enabled                    = false
    log_analytics_workspace_id = null
  }

  assert {
    condition     = length(azurerm_application_insights.main) == 0 && length(azurerm_application_insights_web_test.main) == 0 && length(azurerm_monitor_diagnostic_setting.main) == 0
    error_message = "No resources should be created when enabled is false."
  }

  assert {
    condition     = output.app_insights_id == null && output.connection_string == null
    error_message = "Outputs should be null when the module is disabled."
  }
}
