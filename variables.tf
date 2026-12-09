##-----------------------------------------------------------------------------
## Naming convention
##-----------------------------------------------------------------------------
variable "custom_name" {
  type        = string
  default     = null
  description = "Override default naming convention"
}

variable "resource_position_prefix" {
  type        = bool
  default     = true
  description = <<EOT
Controls the placement of the resource type keyword (e.g., "vnet", "ddospp") in the resource name.

- If true, the keyword is prepended: "vnet-core-dev".
- If false, the keyword is appended: "core-dev-vnet".

This helps maintain naming consistency based on organizational preferences.
EOT
}

##-----------------------------------------------------------------------------
## Labels
##-----------------------------------------------------------------------------
variable "name" {
  type        = string
  default     = "core"
  description = "Name  (e.g. `app` or `cluster`)."
}

variable "environment" {
  type        = string
  default     = "dev"
  description = "Environment (e.g. `prod`, `dev`, `staging`)."
}

variable "managedby" {
  type        = string
  default     = "terraform-az-modules"
  description = "ManagedBy, eg 'terraform-az-modules'."
}

variable "extra_tags" {
  type        = map(string)
  default     = {}
  nullable    = false
  description = "Variable to pass extra tags."
}

variable "repository" {
  type        = string
  default     = "https://github.com/terraform-az-modules/terraform-azure-azure-application-insights"
  description = "Terraform current module repo"

  validation {
    # regex(...) fails if it cannot find a match
    condition     = can(regex("^https://", var.repository))
    error_message = "The module-repo value must be a valid Git repo link."
  }
}

variable "location" {
  type        = string
  description = "The location/region where the virtual network is created. Changing this forces a new resource to be created."
}

variable "deployment_mode" {
  type        = string
  default     = "terraform"
  description = "Specifies how the infrastructure/resource is deployed"
}

variable "label_order" {
  type        = list(string)
  default     = ["name", "environment", "location"]
  description = "The order of labels used to construct resource names or tags. If not specified, defaults to ['name', 'environment', 'location']."
}

##-----------------------------------------------------------------------------
## Global Variables
##-----------------------------------------------------------------------------
variable "resource_group_name" {
  type        = string
  description = "The name of the resource group in which to create the network security group."
}

variable "enabled" {
  type        = bool
  default     = true
  description = "Set to false to prevent the module from creating any resources."
}

variable "application_type" {
  type        = string
  default     = "web"
  description = "(Required) Specifies the type of Application Insights to create. Valid values are ios for iOS, java for Java web, MobileCenter for App Center, Node.JS for Node.js, other for General, phone for Windows Phone, store for Windows Store and web for ASP.NET. Values are case sensitive. Unmatched values are treated as ASP.NET by Azure. Changing this forces a new resource to be created."

  validation {
    condition     = contains(["ios", "java", "MobileCenter", "Node.JS", "other", "phone", "store", "web"], var.application_type)
    error_message = "application_type must be one of ios, java, MobileCenter, Node.JS, other, phone, store or web (case sensitive)."
  }
}

variable "retention_in_days" {
  type        = number
  default     = 90
  description = "Specifies the retention period in days. Possible values are 30, 60, 90, 120, 180, 270, 365, 550 or 730. Defaults to 90."

  validation {
    condition     = contains([30, 60, 90, 120, 180, 270, 365, 550, 730], var.retention_in_days)
    error_message = "retention_in_days must be one of 30, 60, 90, 120, 180, 270, 365, 550 or 730."
  }
}

variable "sampling_percentage" {
  type        = number
  default     = 100
  description = "Specifies the percentage of the data produced by the monitored application that is sampled for Application Insights telemetry. Between 0 and 100."

  validation {
    condition     = var.sampling_percentage >= 0 && var.sampling_percentage <= 100
    error_message = "sampling_percentage must be between 0 and 100."
  }
}

variable "daily_data_cap_in_gb" {
  type        = number
  default     = 30
  description = "Specifies the Application Insights component daily data volume cap in GB."
}

variable "daily_data_cap_notifications_enabled" {
  type        = bool
  default     = false
  description = "Specifies if a notification email will be sent when the daily data volume cap is met. Defaults to false."
}

variable "ip_masking_enabled" {
  type        = bool
  default     = false
  description = "When true, client IPs are masked as 0.0.0.0 in telemetry. When false, the real client IP is logged. Defaults to false here (the provider default is true); the default changes to true in the next major release."
}

variable "workspace_id" {
  type        = string
  default     = null
  description = "(Optional) Specifies the ID of a Log Analytics workspace resource. Changing this forces a new resource to be created."
}

variable "local_authentication_enabled" {
  type        = bool
  default     = false
  description = "(Optional) When true, non-Entra ID (instrumentation key) authentication is allowed. Defaults to false, so only Entra ID authentication works."
}

variable "internet_ingestion_enabled" {
  type        = bool
  default     = false
  description = "(Optional) Should the Application Insights component support ingestion over the public internet? Defaults to false."
}

variable "internet_query_enabled" {
  type        = bool
  default     = false
  description = "(Optional) Should the Application Insights component support querying over the public internet? Defaults to false."
}

variable "force_customer_storage_for_profiler" {
  type        = bool
  default     = false
  description = "Should the Application Insights component force users to create their own storage account for profiling? Defaults to false."
}

variable "web_test_enable" {
  type        = bool
  default     = true
  description = "Enables or disables creation of web availability tests."
}

variable "list_of_test_urls" {
  type        = list(string)
  default     = ["https://www.google.com", "https://www.github.com"]
  description = "List of URLs to use in the availability tests. Example: [\"https://test1.example.com\", \"https://test2.example.com/app\"]. Each test is named after the first label of the URL host (`www.` dropped), so every URL needs a different first host label."

  validation {
    condition = length(distinct([
      for url in var.list_of_test_urls : split(".", replace(replace(replace(url, "https://", ""), "http://", ""), "www.", ""))[0]
    ])) == length(var.list_of_test_urls)
    error_message = "list_of_test_urls gives two web tests the same name: each URL needs a different first host label (e.g. app.example.com and api.example.com, not example.com and example.org)."
  }
}

variable "kind" {
  type        = string
  default     = "ping"
  description = "Specifies the type of web test: ping or multistep."

  validation {
    condition     = contains(["ping", "multistep"], var.kind)
    error_message = "kind must be ping or multistep."
  }
}

variable "frequency" {
  type        = number
  default     = 300
  description = "Interval in seconds between test runs for this WebTest. Default is 300."
}

variable "timeout" {
  type        = number
  default     = 60
  description = "Seconds until this WebTest will timeout and fail. Default is 30."
}

variable "monitored_enabled" {
  type        = bool
  default     = true
  description = "Indicates whether the availability test is enabled."
}

variable "retry_enabled" {
  type        = bool
  default     = true
  description = "Allow for retries should this WebTest fail."
}

variable "description" {
  type        = string
  default     = ""
  description = "Purpose or user-defined descriptive text for this WebTest."
}

variable "geo_locations" {
  type        = list(string)
  default     = ["us-ca-sjc-azr", "us-tx-sn1-azr", "us-il-ch1-azr", "us-va-ash-azr", "us-fl-mia-edge"]
  description = "Specifies a list of locations to physically run the tests from, to give global coverage."
}

variable "header" {
  type        = string
  default     = "<WebTest Name=\"WebTest1\" Id=\"%s\" Enabled=\"True\" CssProjectStructure=\"\" CssIteration=\"\" Timeout=\"0\" WorkItemIds=\"\" xmlns=\"http://microsoft.com/schemas/VisualStudio/TeamTest/2010\" Description=\"%s\" CredentialUserName=\"\" CredentialPassword=\"\" PreAuthenticate=\"True\" Proxy=\"default\" StopOnError=\"False\" RecordedResultFile=\"\" ResultsLocale=\"\"><Items>"
  description = "The XML header template for web test configuration."
}

variable "footer" {
  type        = string
  default     = "</Items></WebTest>"
  description = "The XML footer template for web test configuration."
}

variable "test_body" {
  type        = string
  default     = "<Request Method=\"GET\" Guid=\"%s\" Version=\"1.1\" Url=\"%s\" ThinkTime=\"0\" Timeout=\"300\" ParseDependentRequests=\"PARSEDEPS\" FollowRedirects=\"True\" RecordResult=\"True\" Cache=\"True\" ResponseTimeGoal=\"0\" Encoding=\"utf-8\" ExpectedHttpStatusCode=\"200\" ExpectedResponseUrl=\"\" ReportingName=\"\" IgnoreHttpStatusCode=\"False\" />"
  description = "WebTest XML request body. If overridden, make sure to retain all the string format() parameters needed for the configuration."
}

variable "parse_deps" {
  type        = bool
  default     = false
  description = "Retrieve resources linked to by the test URL as part of the web test. Valid values are true or false. Default is false."
}

##-----------------------------------------------------------------------------
## Standard interfaces (Azure module standard items 3 to 5)
##-----------------------------------------------------------------------------
variable "lock" {
  type = object({
    kind = string
    name = optional(string, null)
  })
  default     = null
  description = <<DESCRIPTION
Management lock on the Application Insights component. Default `null` (no lock).

- `kind` - (Required) `CanNotDelete` or `ReadOnly`.
- `name` - (Optional) Lock name. Defaults to `lock-<kind>`.
DESCRIPTION

  validation {
    condition     = var.lock == null || contains(["CanNotDelete", "ReadOnly"], try(var.lock.kind, ""))
    error_message = "lock.kind must be CanNotDelete or ReadOnly."
  }
}

variable "role_assignments" {
  type = map(object({
    role_definition_id_or_name             = string
    principal_id                           = string
    description                            = optional(string, null)
    skip_service_principal_aad_check       = optional(bool, false)
    condition                              = optional(string, null)
    condition_version                      = optional(string, null)
    delegated_managed_identity_resource_id = optional(string, null)
    principal_type                         = optional(string, null)
  }))
  default     = {}
  nullable    = false
  description = <<DESCRIPTION
Azure RBAC role assignments on the Application Insights component, keyed by any static name.

- `role_definition_id_or_name` - (Required) Role definition ID (`/providers/Microsoft.Authorization/roleDefinitions/...`) or built-in role name, e.g. `Monitoring Reader`.
- `principal_id` - (Required) Object ID of the user, group or service principal.
- `description` - (Optional) Description of the assignment.
- `skip_service_principal_aad_check` - (Optional) Skip the Entra ID check for a new service principal. Default `false`.
- `condition` - (Optional) ABAC condition.
- `condition_version` - (Optional) Condition version, `2.0`.
- `delegated_managed_identity_resource_id` - (Optional) Delegated managed identity resource ID (cross tenant).
- `principal_type` - (Optional) `User`, `Group` or `ServicePrincipal`.
DESCRIPTION

  validation {
    condition     = alltrue([for k, v in var.role_assignments : v.principal_type == null || contains(["User", "Group", "ServicePrincipal"], coalesce(v.principal_type, "User"))])
    error_message = "role_assignments[*].principal_type must be User, Group or ServicePrincipal."
  }

  validation {
    condition     = alltrue([for k, v in var.role_assignments : v.condition_version == null || v.condition_version == "2.0"])
    error_message = "role_assignments[*].condition_version must be 2.0."
  }
}

variable "diagnostic_settings" {
  type = map(object({
    name                                     = optional(string, null)
    log_categories                           = optional(set(string), [])
    log_groups                               = optional(set(string), ["allLogs"])
    metric_categories                        = optional(set(string), ["AllMetrics"])
    log_analytics_destination_type           = optional(string, "Dedicated")
    workspace_resource_id                    = optional(string, null)
    storage_account_resource_id              = optional(string, null)
    event_hub_authorization_rule_resource_id = optional(string, null)
    event_hub_name                           = optional(string, null)
    marketplace_partner_resource_id          = optional(string, null)
  }))
  default     = {}
  nullable    = false
  description = <<DESCRIPTION
Diagnostic settings for the Application Insights component, keyed by any static name. Each needs at least one destination.

- `name` - (Optional) Setting name. Defaults to a name built from the key and the module name.
- `log_categories` - (Optional) Log categories, e.g. `AppRequests`, `AppExceptions`. Default `[]`.
- `log_groups` - (Optional) Log category groups, `allLogs` or `audit`. Default `["allLogs"]`. Set `[]` when using `log_categories`.
- `metric_categories` - (Optional) Metric categories. Default `["AllMetrics"]`.
- `log_analytics_destination_type` - (Optional) `Dedicated` (resource specific tables) or `AzureDiagnostics`. Default `Dedicated`.
- `workspace_resource_id` - (Optional) Log Analytics workspace ID.
- `storage_account_resource_id` - (Optional) Storage account ID.
- `event_hub_authorization_rule_resource_id` - (Optional) Event Hub namespace authorization rule ID.
- `event_hub_name` - (Optional) Event Hub name. Defaults to one per category when unset.
- `marketplace_partner_resource_id` - (Optional) Marketplace partner solution ID.
DESCRIPTION

  validation {
    condition = alltrue([for k, v in var.diagnostic_settings :
      v.workspace_resource_id != null || v.storage_account_resource_id != null || v.event_hub_authorization_rule_resource_id != null || v.marketplace_partner_resource_id != null
    ])
    error_message = "Each diagnostic_settings entry needs a workspace, storage account, event hub or marketplace partner destination."
  }

  validation {
    condition     = alltrue([for k, v in var.diagnostic_settings : contains(["Dedicated", "AzureDiagnostics"], v.log_analytics_destination_type)])
    error_message = "diagnostic_settings[*].log_analytics_destination_type must be Dedicated or AzureDiagnostics."
  }

  validation {
    condition     = alltrue([for k, v in var.diagnostic_settings : alltrue([for g in v.log_groups : contains(["allLogs", "audit"], g)])])
    error_message = "diagnostic_settings[*].log_groups may contain allLogs and audit only."
  }
}
