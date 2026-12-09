##-----------------------------------------------------------------------------
## Test harness: calls the module with a legacy diagnostics workspace ID that
## is unknown at plan, like a workspace created in the same configuration.
## The plan fails with "Invalid count argument" if the legacy diagnostic
## setting's count depends on that ID.
##-----------------------------------------------------------------------------
terraform {
  required_version = ">= 1.10.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 4.78.0"
    }
    random = {
      source  = "hashicorp/random"
      version = ">= 3.0"
    }
  }
}

resource "random_uuid" "workspace" {}

module "application_insights" {
  source                     = "../.."
  name                       = "app"
  environment                = "test"
  location                   = "centralus"
  resource_group_name        = "rg-app"
  log_analytics_workspace_id = random_uuid.workspace.id
}

output "app_insights_id" {
  value       = module.application_insights.app_insights_id
  description = "ID of the component planned by the harness."
}
