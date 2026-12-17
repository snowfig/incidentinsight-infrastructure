resource "azurerm_network_interface" "api_secondary" {
  name                = "${var.resource_names.api_nic}-2"
  location            = "belgiumcentral"
  resource_group_name = azurerm_resource_group.project.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.api.id
    private_ip_address_allocation = "Dynamic"
  }
}

resource "azurerm_network_interface_security_group_association" "api_secondary" {
  network_interface_id      = azurerm_network_interface.api_secondary.id
  network_security_group_id = azurerm_network_security_group.api.id
}

resource "azurerm_linux_virtual_machine" "api_secondary" {
  name                = "${var.resource_names.api_vm}-2"
  location            = "belgiumcentral"
  resource_group_name = azurerm_resource_group.project.name
  size                = "Standard_B2s_v2"
  admin_username      = "azureuser"

  disable_password_authentication = true

  network_interface_ids = [
    azurerm_network_interface.api_secondary.id
  ]

  admin_ssh_key {
    username   = "azureuser"
    public_key = file(pathexpand(var.ssh_public_key_path))
  }

  identity {
    type = "SystemAssigned"
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
    disk_size_gb         = 30
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "ubuntu-24_04-lts"
    sku       = "server"
    version   = "latest"
  }
}

resource "azurerm_role_assignment" "api_secondary_blob_access" {
  scope                = azurerm_storage_container.reports.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = azurerm_linux_virtual_machine.api_secondary.identity[0].principal_id
}