##-----------------------------------------------------------------------------
## Deprecated variables. They keep working; each one is removed in the next
## major release. Use the input named in the description.
##-----------------------------------------------------------------------------

variable "diagnostic_setting_enable" {
  type        = bool
  default     = true
  description = "DEPRECATED: use `diagnostic_settings`. Creates one diagnostic setting for Application Insights that sends to `log_analytics_workspace_id`, `storage_account_id` or `eventhub_authorization_rule_id`. When true, set one of those or at least one `diagnostic_settings` entry; when `diagnostic_settings` is set and none of the legacy destinations is, the legacy setting is not created. Removed in the next major release."

  validation {
    condition     = !var.enabled || !var.diagnostic_setting_enable || var.log_analytics_workspace_id != null || var.storage_account_id != null || var.eventhub_authorization_rule_id != null || length(var.diagnostic_settings) > 0
    error_message = "diagnostic_setting_enable is true but no destination is set: set log_analytics_workspace_id, storage_account_id or eventhub_authorization_rule_id, add a diagnostic_settings entry, or set diagnostic_setting_enable = false."
  }
}

variable "log_analytics_workspace_id" {
  type        = string
  default     = null
  description = "DEPRECATED: use `diagnostic_settings[*].workspace_resource_id`. The ID of the Log Analytics workspace for the setting created by `diagnostic_setting_enable`. Removed in the next major release."
}

variable "log_analytics_destination_type" {
  type        = string
  default     = "AzureDiagnostics"
  description = "DEPRECATED: use `diagnostic_settings[*].log_analytics_destination_type`. AzureDiagnostics or Dedicated, for the setting created by `diagnostic_setting_enable`. Default AzureDiagnostics. Removed in the next major release."

  validation {
    condition     = contains(["AzureDiagnostics", "Dedicated"], var.log_analytics_destination_type)
    error_message = "log_analytics_destination_type must be AzureDiagnostics or Dedicated."
  }
}

variable "log_category" {
  type        = string
  default     = null
  description = "DEPRECATED: use `diagnostic_settings[*].log_categories`. Log category for the setting created by `diagnostic_setting_enable`. Removed in the next major release."
}

variable "metric_category" {
  type        = string
  default     = "AllMetrics"
  description = "DEPRECATED: use `diagnostic_settings[*].metric_categories`. Metric category for the setting created by `diagnostic_setting_enable`. Removed in the next major release."
}

variable "log_category_group" {
  type        = string
  default     = "AllLogs"
  description = "DEPRECATED: use `diagnostic_settings[*].log_groups`. Log category group for the setting created by `diagnostic_setting_enable`. Removed in the next major release."
}

variable "storage_account_id" {
  type        = string
  default     = null
  description = "DEPRECATED: use `diagnostic_settings[*].storage_account_resource_id`. Storage Account for the setting created by `diagnostic_setting_enable`. Removed in the next major release."
}

variable "eventhub_name" {
  type        = string
  default     = null
  description = "DEPRECATED: use `diagnostic_settings[*].event_hub_name`. Event Hub for the setting created by `diagnostic_setting_enable`. Removed in the next major release."
}

variable "eventhub_authorization_rule_id" {
  type        = string
  default     = null
  description = "DEPRECATED: use `diagnostic_settings[*].event_hub_authorization_rule_resource_id`. Event Hub Namespace Authorization Rule for the setting created by `diagnostic_setting_enable`. Removed in the next major release."
}
