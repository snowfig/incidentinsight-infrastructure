output "resource_group_name" {
  description = "Name of the project resource group."
  value       = azurerm_resource_group.project.name
}

output "resource_group_location" {
  description = "Azure region of the project resource group."
  value       = azurerm_resource_group.project.location
}
