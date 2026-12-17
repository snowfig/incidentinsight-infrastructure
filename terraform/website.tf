resource "azurerm_service_plan" "website" {
  name                = "asp-incidentinsight-web"
  resource_group_name = azurerm_resource_group.project.name
  location            = "belgiumcentral"

  os_type  = "Linux"
  sku_name = "F1"
}

resource "azurerm_linux_web_app" "website" {
  name                = "incidentinsight-web-snowfig0977811"
  resource_group_name = azurerm_resource_group.project.name
  location            = "belgiumcentral"
  service_plan_id     = azurerm_service_plan.website.id

  https_only = true

  app_settings = {
    SCM_DO_BUILD_DURING_DEPLOYMENT = "true"
  }

  site_config {
    always_on = false

    application_stack {
      python_version = "3.12"
    }
  }
}

output "website_url" {
  description = "HTTPS address of the IncidentInsight website."
  value       = "https://${azurerm_linux_web_app.website.default_hostname}"
}