##-----------------------------------------------------------------------------
## Outputs
##-----------------------------------------------------------------------------
output "resource_id" {
  value       = try(azurerm_application_insights.main[0].id, null)
  description = "The ID of the Application Insights component, or null when the module is disabled."
}

output "name" {
  value       = try(azurerm_application_insights.main[0].name, null)
  description = "The name of the Application Insights component, or null when the module is disabled."
}

output "resource" {
  value       = try(azurerm_application_insights.main[0], null)
  description = "The whole Application Insights component object. Sensitive because it holds `instrumentation_key` and `connection_string`."
  sensitive   = true
}

output "app_insights_id" {
  value       = try(azurerm_application_insights.main[0].id, null)
  description = "The ID of the Application Insights component."
}

output "app_insights_app_id" {
  value       = try(azurerm_application_insights.main[0].app_id, null)
  description = "The App ID associated with this Application Insights component."
}

output "instrumentation_key" {
  value       = try(azurerm_application_insights.main[0].instrumentation_key, null)
  description = "The Instrumentation Key for this Application Insights component. (Sensitive)"
  sensitive   = true
}

output "connection_string" {
  value       = try(azurerm_application_insights.main[0].connection_string, null)
  description = "The Connection String for this Application Insights component. (Sensitive)"
  sensitive   = true
}
