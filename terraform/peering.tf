data "azurerm_virtual_network" "hub" {
  name                = "vnet-lab01-hub-01"
  resource_group_name = "rg-lab01-connectivity"
}

resource "azurerm_virtual_network_peering" "hub_to_application" {
  name                      = "peer-hub-to-lab02-at"
  resource_group_name       = data.azurerm_virtual_network.hub.resource_group_name
  virtual_network_name      = data.azurerm_virtual_network.hub.name
  remote_virtual_network_id = azurerm_virtual_network.application.id

  allow_virtual_network_access = true
  allow_forwarded_traffic      = false
  allow_gateway_transit        = false
  use_remote_gateways          = false

  depends_on = [
    azurerm_subnet.integration,
    azurerm_subnet.endpoints
  ]
}

resource "azurerm_virtual_network_peering" "application_to_hub" {
  name                      = "peer-lab02-at-to-hub"
  resource_group_name       = azurerm_resource_group.application.name
  virtual_network_name      = azurerm_virtual_network.application.name
  remote_virtual_network_id = data.azurerm_virtual_network.hub.id

  allow_virtual_network_access = true
  allow_forwarded_traffic      = false
  allow_gateway_transit        = false
  use_remote_gateways          = false

  depends_on = [
    azurerm_virtual_network_peering.hub_to_application
  ]
}