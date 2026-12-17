resource "azurerm_lb" "api" {
  name                = "${var.resource_names.api_vm}-internal-lb"
  location            = "belgiumcentral"
  resource_group_name = azurerm_resource_group.project.name
  sku                 = "Standard"

  frontend_ip_configuration {
    name                          = "api-frontend"
    subnet_id                     = azurerm_subnet.api.id
    private_ip_address_allocation = "Static"
    private_ip_address            = var.lb_private_ip
  }
}

resource "azurerm_lb_backend_address_pool" "api" {
  name            = "api-backend"
  loadbalancer_id = azurerm_lb.api.id
}

resource "azurerm_network_interface_backend_address_pool_association" "api_primary" {
  network_interface_id    = azurerm_network_interface.api.id
  ip_configuration_name   = "internal"
  backend_address_pool_id = azurerm_lb_backend_address_pool.api.id
}

resource "azurerm_network_interface_backend_address_pool_association" "api_secondary" {
  network_interface_id    = azurerm_network_interface.api_secondary.id
  ip_configuration_name   = "internal"
  backend_address_pool_id = azurerm_lb_backend_address_pool.api.id
}

resource "azurerm_lb_probe" "api" {
  name            = "api-tcp-probe"
  loadbalancer_id = azurerm_lb.api.id
  protocol        = "Tcp"
  port            = 8001
}

resource "azurerm_lb_rule" "api" {
  name                           = "api-rule"
  loadbalancer_id                = azurerm_lb.api.id
  protocol                       = "Tcp"
  frontend_port                  = 8001
  backend_port                   = 8001
  frontend_ip_configuration_name = "api-frontend"
  backend_address_pool_ids       = [azurerm_lb_backend_address_pool.api.id]
  probe_id                       = azurerm_lb_probe.api.id
}