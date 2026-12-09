mock_provider "azurerm" {
  mock_resource "azurerm_application_insights" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-app/providers/Microsoft.Insights/components/appsights-app"
    }
  }
}

mock_provider "random" {
  # tests/setup passes a random_uuid ID as a workspace ID that is unknown at plan.
  mock_resource "random_uuid" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-app/providers/Microsoft.OperationalInsights/workspaces/log-app"
    }
  }
}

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

# Standard outputs (item 2).
run "standard_outputs" {
  command = apply

  assert {
    condition     = output.resource_id == azurerm_application_insights.main[0].id && output.name == azurerm_application_insights.main[0].name
    error_message = "resource_id and name should come from the component."
  }

  assert {
    condition     = nonsensitive(output.resource.id) == azurerm_application_insights.main[0].id
    error_message = "resource should be the whole component object."
  }

  assert {
    condition     = length(azurerm_management_lock.this) == 0 && length(azurerm_role_assignment.this) == 0 && length(azurerm_monitor_diagnostic_setting.this) == 0
    error_message = "No lock, role assignment or standard diagnostic setting should be created by default."
  }
}

# Standard interfaces (items 3 to 5) on the component.
run "standard_interfaces" {
  command = apply

  variables {
    log_analytics_workspace_id = null
    diagnostic_settings = {
      workspace = {
        workspace_resource_id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-app/providers/Microsoft.OperationalInsights/workspaces/log-app"
      }
      storage = {
        storage_account_resource_id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-app/providers/Microsoft.Storage/storageAccounts/stapp"
        log_groups                  = ["audit"]
        metric_categories           = []
      }
    }
    role_assignments = {
      by_name = {
        role_definition_id_or_name = "Monitoring Reader"
        principal_id               = "11111111-1111-1111-1111-111111111111"
      }
      by_id = {
        role_definition_id_or_name = "/providers/Microsoft.Authorization/roleDefinitions/43d0d8ad-25c7-4714-9337-8ba259a9fe05"
        principal_id               = "22222222-2222-2222-2222-222222222222"
        principal_type             = "ServicePrincipal"
      }
    }
    lock = {
      kind = "CanNotDelete"
    }
  }

  assert {
    condition     = length(azurerm_monitor_diagnostic_setting.main) == 0
    error_message = "The legacy diagnostic setting should not be created when only diagnostic_settings sets a destination."
  }

  assert {
    condition     = length(azurerm_monitor_diagnostic_setting.this) == 2 && alltrue([for d in azurerm_monitor_diagnostic_setting.this : d.target_resource_id == azurerm_application_insights.main[0].id])
    error_message = "One diagnostic setting per diagnostic_settings entry should target the component."
  }

  assert {
    condition     = azurerm_monitor_diagnostic_setting.this["workspace"].log_analytics_destination_type == "Dedicated"
    error_message = "log_analytics_destination_type should default to Dedicated."
  }

  assert {
    condition     = [for l in azurerm_monitor_diagnostic_setting.this["storage"].enabled_log : l.category_group] == ["audit"] && length(azurerm_monitor_diagnostic_setting.this["storage"].enabled_metric) == 0
    error_message = "log_groups and metric_categories should be passed through."
  }

  assert {
    condition     = azurerm_role_assignment.this["by_name"].role_definition_name == "Monitoring Reader"
    error_message = "A role name should set role_definition_name."
  }

  assert {
    condition     = azurerm_role_assignment.this["by_id"].role_definition_id == "/providers/Microsoft.Authorization/roleDefinitions/43d0d8ad-25c7-4714-9337-8ba259a9fe05"
    error_message = "A role definition ID should set role_definition_id."
  }

  assert {
    condition     = alltrue([for r in azurerm_role_assignment.this : r.scope == azurerm_application_insights.main[0].id])
    error_message = "Role assignments should be scoped to the component."
  }

  assert {
    condition     = azurerm_management_lock.this[0].lock_level == "CanNotDelete" && azurerm_management_lock.this[0].name == "lock-CanNotDelete" && azurerm_management_lock.this[0].scope == azurerm_application_insights.main[0].id
    error_message = "The lock should be created on the component with the default name."
  }
}

# Disabled module with standard interfaces set: nothing is created.
run "standard_interfaces_disabled" {
  command = plan

  variables {
    enabled = false
    lock    = { kind = "ReadOnly" }
    role_assignments = {
      reader = {
        role_definition_id_or_name = "Monitoring Reader"
        principal_id               = "11111111-1111-1111-1111-111111111111"
      }
    }
  }

  assert {
    condition     = length(azurerm_management_lock.this) == 0 && length(azurerm_role_assignment.this) == 0 && output.resource_id == null
    error_message = "No interface resources should be created when enabled is false."
  }
}

# Two URLs whose first host label is the same would give two web tests the same name.
run "duplicate_web_test_names_rejected" {
  command = plan

  variables {
    list_of_test_urls = ["https://app.example.com/a", "https://app.example.com/b"]
  }

  expect_failures = [
    var.list_of_test_urls,
  ]
}

run "distinct_web_test_names" {
  command = plan

  variables {
    list_of_test_urls = ["https://app.example.com", "http://www.api.example.com/health"]
  }

  assert {
    condition     = [for t in azurerm_application_insights_web_test.main : t.name] == ["app", "api"]
    error_message = "Web test names should be the first host label of each URL."
  }
}

run "invalid_application_type" {
  command = plan

  variables {
    application_type = "Web"
  }

  expect_failures = [
    var.application_type,
  ]
}

run "invalid_retention_in_days" {
  command = plan

  variables {
    retention_in_days = 45
  }

  expect_failures = [
    var.retention_in_days,
  ]
}

run "invalid_sampling_percentage" {
  command = plan

  variables {
    sampling_percentage = 101
  }

  expect_failures = [
    var.sampling_percentage,
  ]
}

run "invalid_kind" {
  command = plan

  variables {
    kind = "standard"
  }

  expect_failures = [
    var.kind,
  ]
}

run "invalid_log_analytics_destination_type" {
  command = plan

  variables {
    log_analytics_destination_type = "Resource"
  }

  expect_failures = [
    var.log_analytics_destination_type,
  ]
}

run "invalid_lock_kind" {
  command = plan

  variables {
    lock = { kind = "Delete" }
  }

  expect_failures = [
    var.lock,
  ]
}

run "diagnostic_settings_without_destination_rejected" {
  command = plan

  variables {
    diagnostic_settings = {
      empty = {}
    }
  }

  expect_failures = [
    var.diagnostic_settings,
  ]
}

# Legacy destination only known after apply (workspace created in the same
# configuration): the count of the legacy setting must stay known at plan.
# Runs the module through tests/setup; the plan errors with "Invalid count
# argument" if it does not.
run "legacy_diagnostics_with_unknown_workspace" {
  command = apply

  module {
    source = "./tests/setup"
  }

  providers = {
    azurerm = azurerm
    random  = random
  }

  assert {
    condition     = output.app_insights_id == "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-app/providers/Microsoft.Insights/components/appsights-app"
    error_message = "The module should plan and apply with a legacy workspace ID that is unknown at plan."
  }
}
