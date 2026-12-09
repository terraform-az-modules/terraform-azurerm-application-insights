##-----------------------------------------------------------------------------
## Locals
##-----------------------------------------------------------------------------
locals {
  name           = var.custom_name != null ? var.custom_name : module.labels.id
  web_test_names = [for url in var.list_of_test_urls : split(".", replace(replace(replace(url, "https://", ""), "http://", ""), "www.", ""))[0]]

  # Legacy diagnostic setting (diagnostic_setting_enable). Without diagnostic_settings
  # it is created exactly as before, so a destination ID known only after apply still
  # gives a known count. With diagnostic_settings it is created only when one of its own
  # destinations is set (those IDs must then be known at plan).
  legacy_diagnostic_setting_enabled = var.enabled && var.diagnostic_setting_enable && (
    length(var.diagnostic_settings) == 0 ||
    var.log_analytics_workspace_id != null || var.storage_account_id != null || var.eventhub_authorization_rule_id != null
  )

  role_definition_resource_substring = "/providers/Microsoft.Authorization/roleDefinitions"
}
