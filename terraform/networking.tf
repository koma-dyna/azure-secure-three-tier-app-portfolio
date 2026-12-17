resource "azurerm_virtual_network" "application" {
  name                = "vnet-lab02-dev-at-01"
  location            = local.location
  resource_group_name = azurerm_resource_group.application.name
  address_space       = ["10.83.0.0/16"]

  tags = local.tags
}

resource "azurerm_subnet" "integration" {
  name                 = "snet-integration-01"
  resource_group_name  = azurerm_resource_group.application.name
  virtual_network_name = azurerm_virtual_network.application.name
  address_prefixes     = ["10.83.1.0/26"]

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

resource "azurerm_subnet" "endpoints" {
  name                 = "snet-private-endpoints-01"
  resource_group_name  = azurerm_resource_group.application.name
  virtual_network_name = azurerm_virtual_network.application.name
  address_prefixes     = ["10.83.2.0/24"]

  private_endpoint_network_policies = "Disabled"
}

resource "azurerm_subnet" "bastion" {
  name                 = "AzureBastionSubnet"
  resource_group_name  = azurerm_resource_group.application.name
  virtual_network_name = azurerm_virtual_network.application.name
  address_prefixes     = ["10.83.4.0/26"]
}

resource "azurerm_subnet" "management" {
  name                 = "snet-management-01"
  resource_group_name  = azurerm_resource_group.application.name
  virtual_network_name = azurerm_virtual_network.application.name
  address_prefixes     = ["10.83.3.0/28"]
}