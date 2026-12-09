provider "azurerm" {
  features {}
}

##-----------------------------------------------------------------------------
## Resource Group module call
## Resource group in which all resources will be deployed.
##-----------------------------------------------------------------------------
module "resource_group" {
  source      = "terraform-az-modules/resource-group/azurerm"
  version     = "1.0.4"
  name        = "core"
  environment = "dev"
  location    = "centralus"
  label_order = ["name", "environment", "location"]
}

module "log-analytics" {
  source                      = "terraform-az-modules/log-analytics/azurerm"
  version                     = "2.1.1"
  name                        = "core"
  environment                 = "dev"
  label_order                 = ["name", "environment", "location"]
  log_analytics_workspace_sku = "PerGB2018"
  resource_group_name         = module.resource_group.resource_group_name
  location                    = module.resource_group.resource_group_location
}

##-----------------------------------------------------------------------------
## Storage account that receives a copy of the diagnostic logs
##-----------------------------------------------------------------------------
module "storage" {
  source                            = "terraform-az-modules/storage/azurerm"
  version                           = "4.0.0"
  name                              = "core"
  environment                       = "dev"
  label_order                       = ["name", "environment", "location"]
  resource_group_name               = module.resource_group.resource_group_name
  location                          = module.resource_group.resource_group_location
  storage_account_name              = "stappidiag4821"
  account_kind                      = "StorageV2"
  account_tier                      = "Standard"
  account_replication_type          = "LRS"
  shared_access_key_enabled         = false
  enable_diagnostic                 = false
  enable_advanced_threat_protection = false
}

data "azurerm_client_config" "current" {}

module "application-insights" {
  source                               = "../.."
  name                                 = "core"
  environment                          = "dev"
  resource_group_name                  = module.resource_group.resource_group_name
  location                             = module.resource_group.resource_group_location
  workspace_id                         = module.log-analytics.workspace_id
  application_type                     = "web"
  retention_in_days                    = 180
  sampling_percentage                  = 50
  daily_data_cap_in_gb                 = 10
  daily_data_cap_notifications_enabled = true
  ip_masking_enabled                   = true
  local_authentication_enabled         = false
  internet_ingestion_enabled           = false
  internet_query_enabled               = false

  # Availability tests. Each URL needs a different first host label: it names the test.
  web_test_enable   = true
  list_of_test_urls = ["https://app.example.com", "https://api.example.com/health"]
  kind              = "ping"
  frequency         = 300
  timeout           = 60
  geo_locations     = ["us-tx-sn1-azr", "us-il-ch1-azr", "emea-nl-ams-azr"]

  # Standard interfaces. The legacy single-destination flags
  # (log_analytics_workspace_id, storage_account_id, ...) are deprecated.
  diagnostic_settings = {
    workspace = {
      workspace_resource_id          = module.log-analytics.workspace_id
      log_analytics_destination_type = "Dedicated"
    }
    storage = {
      storage_account_resource_id = module.storage.storage_account_id
      log_groups                  = ["audit"]
      metric_categories           = []
    }
  }

  role_assignments = {
    reader = {
      role_definition_id_or_name = "Monitoring Reader"
      principal_id               = data.azurerm_client_config.current.object_id
    }
  }

  lock = {
    kind = "CanNotDelete"
  }
}
