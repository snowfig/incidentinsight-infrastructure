resource "azurerm_virtual_network" "project" {
  name                = var.resource_names.vnet
  location            = "belgiumcentral"
  resource_group_name = azurerm_resource_group.project.name
  address_space       = [var.network_config.vnet_cidr]
}

resource "azurerm_subnet" "api" {
  name                 = var.resource_names.api_subnet
  resource_group_name  = azurerm_resource_group.project.name
  virtual_network_name = azurerm_virtual_network.project.name
  address_prefixes     = [var.network_config.api_subnet_cidr]
  service_endpoints    = ["Microsoft.Storage"]
}

resource "azurerm_public_ip" "api" {
  name                = var.resource_names.api_public_ip
  location            = "belgiumcentral"
  resource_group_name = azurerm_resource_group.project.name
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_network_security_group" "api" {
  name                = var.resource_names.api_nsg
  location            = "belgiumcentral"
  resource_group_name = azurerm_resource_group.project.name

  security_rule {
    name                       = "Allow-SSH-From-My-IP"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = var.admin_cidr
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "Allow-API-From-Website-Subnet"
    priority                   = 110
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "8001"
    source_address_prefix      = var.network_config.web_subnet_cidr
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "Allow-Load-Balancer-Probe"
    priority                   = 115
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "8001"
    source_address_prefix      = "AzureLoadBalancer"
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "Deny-API-From-Other-Sources"
    priority                   = 120
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "8001"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
}

resource "azurerm_network_interface" "api" {
  name                = var.resource_names.api_nic
  location            = "belgiumcentral"
  resource_group_name = azurerm_resource_group.project.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.api.id
    private_ip_address_allocation = "Static"
    private_ip_address            = var.network_config.api_private_ip
    public_ip_address_id          = azurerm_public_ip.api.id
  }
}

resource "azurerm_network_interface_security_group_association" "api" {
  network_interface_id      = azurerm_network_interface.api.id
  network_security_group_id = azurerm_network_security_group.api.id
}

resource "azurerm_linux_virtual_machine" "api" {
  name                = var.resource_names.api_vm
  location            = "belgiumcentral"
  resource_group_name = azurerm_resource_group.project.name
  size                = "Standard_B2s_v2"
  admin_username      = "azureuser"

  disable_password_authentication = true

  network_interface_ids = [
    azurerm_network_interface.api.id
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

output "api_public_ip" {
  description = "Public IP address used to administer the API VM."
  value       = azurerm_public_ip.api.ip_address
}


