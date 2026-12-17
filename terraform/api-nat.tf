resource "azurerm_public_ip" "api_nat" {
  name                = "${var.resource_names.vnet}-nat-ip"
  location            = azurerm_virtual_network.project.location
  resource_group_name = azurerm_resource_group.project.name
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_nat_gateway" "api" {
  name                = "${var.resource_names.vnet}-nat"
  location            = azurerm_virtual_network.project.location
  resource_group_name = azurerm_resource_group.project.name
  sku_name            = "Standard"
}

resource "azurerm_nat_gateway_public_ip_association" "api" {
  nat_gateway_id       = azurerm_nat_gateway.api.id
  public_ip_address_id = azurerm_public_ip.api_nat.id
}

resource "azurerm_subnet_nat_gateway_association" "api" {
  subnet_id      = azurerm_subnet.api.id
  nat_gateway_id = azurerm_nat_gateway.api.id
}