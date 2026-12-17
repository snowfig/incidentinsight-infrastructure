resource "azurerm_service_plan" "website" {
  name                = var.resource_names.website_plan
  resource_group_name = azurerm_resource_group.project.name
  location            = "belgiumcentral"

  os_type  = "Linux"
  sku_name = "B1"
}

resource "azurerm_linux_web_app" "website" {
  name                      = var.website_name
  resource_group_name       = azurerm_resource_group.project.name
  location                  = "belgiumcentral"
  service_plan_id           = azurerm_service_plan.website.id
  virtual_network_subnet_id = azurerm_subnet.website_integration.id

  https_only = true

  app_settings = {
    SCM_DO_BUILD_DURING_DEPLOYMENT = "true"
    API_BASE_URL                   = var.api_base_url
  }

  site_config {
    always_on = false

    application_stack {
      python_version = "3.12"
    }
  }
}

resource "azurerm_subnet" "website_integration" {
  name                 = var.resource_names.website_subnet
  resource_group_name  = azurerm_resource_group.project.name
  virtual_network_name = azurerm_virtual_network.project.name
  address_prefixes     = [var.network_config.web_subnet_cidr]

  delegation {
    name = "app-service-delegation"

    service_delegation {
      name = "Microsoft.Web/serverFarms"

      actions = [
        "Microsoft.Network/virtualNetworks/subnets/action"
      ]
    }
  }
}

output "website_url" {
  description = "HTTPS address of the IncidentInsight website."
  value       = "https://${azurerm_linux_web_app.website.default_hostname}"
}