##-----------------------------------------------------------------------------
## Locals
##-----------------------------------------------------------------------------
locals {
  name           = var.custom_name != null ? var.custom_name : module.labels.id
  web_test_names = [for url in var.list_of_test_urls : split(".", replace(replace(replace(url, "https://", ""), "http://", ""), "www.", ""))[0]]

  # Legacy diagnostic setting (diagnostic_setting_enable) needs one of its own destinations.
  legacy_diagnostic_destination_set = var.log_analytics_workspace_id != null || var.storage_account_id != null || var.eventhub_authorization_rule_id != null

  role_definition_resource_substring = "/providers/Microsoft.Authorization/roleDefinitions"
}
