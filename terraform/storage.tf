# Trusted-service bypass is disabled intentionally; the API uses its allowed subnet.
#trivy:ignore:AVD-AZU-0010
resource "azurerm_storage_account" "reports" {
  name                     = var.storage_account_name
  resource_group_name      = azurerm_resource_group.project.name
  location                 = "belgiumcentral"
  account_tier             = "Standard"
  account_replication_type = "LRS"

  min_tls_version                 = "TLS1_2"
  allow_nested_items_to_be_public = false

  network_rules {
    default_action             = "Deny"
    virtual_network_subnet_ids = [azurerm_subnet.api.id]
    bypass                     = ["None"]
  }

  tags = {
    project     = "IncidentInsight"
    environment = "student"
    managed_by  = "Terraform"
  }
}

resource "azurerm_storage_container" "reports" {
  name                  = "incident-reports"
  storage_account_id    = azurerm_storage_account.reports.id
  container_access_type = "private"
}
