provider "azurerm" {
  features {}
}

##-----------------------------------------------------------------------------
## Resource Group
##-----------------------------------------------------------------------------
module "resource_group" {
  source      = "terraform-az-modules/resource-group/azurerm"
  version     = "1.0.4"
  name        = "app"
  environment = "test"
  location    = "centralus"
  label_order = ["name", "environment", "location"]
}

##-----------------------------------------------------------------------------
## Application Insights: web component with the default availability tests.
## No diagnostics destination in this example, so diagnostic settings are off.
##-----------------------------------------------------------------------------
module "application-insights" {
  source                    = "../../"
  name                      = "app"
  environment               = "test"
  resource_group_name       = module.resource_group.resource_group_name
  location                  = module.resource_group.resource_group_location
  diagnostic_setting_enable = false
}
