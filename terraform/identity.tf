resource "azurerm_role_assignment" "api_blob_access" {
  scope                = azurerm_storage_container.reports.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = azurerm_linux_virtual_machine.api.identity[0].principal_id
}
