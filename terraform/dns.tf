resource "azurerm_private_dns_zone" "appservice" {
  name                = "privatelink.azurewebsites.net"
  resource_group_name = azurerm_resource_group.application.name

  tags = local.tags
}

resource "azurerm_private_dns_zone_virtual_network_link" "application" {
  name                  = "link-lab02-appservice-dns"
  resource_group_name   = azurerm_resource_group.application.name
  private_dns_zone_name = azurerm_private_dns_zone.appservice.name
  virtual_network_id    = azurerm_virtual_network.application.id

  registration_enabled = false

  tags = local.tags
}

resource "azurerm_private_dns_zone_virtual_network_link" "hub" {
  name                  = "link-lab01-hub-appservice-dns"
  resource_group_name   = azurerm_resource_group.application.name
  private_dns_zone_name = azurerm_private_dns_zone.appservice.name
  virtual_network_id    = data.azurerm_virtual_network.hub.id

  registration_enabled = false

  tags = local.tags
}

resource "azurerm_private_dns_zone" "sql" {
  name                = "privatelink.database.windows.net"
  resource_group_name = azurerm_resource_group.application.name

  tags = local.tags
}

resource "azurerm_private_dns_zone_virtual_network_link" "sql_application" {
  name                  = "link-lab02-sql-dns"
  resource_group_name   = azurerm_resource_group.application.name
  private_dns_zone_name = azurerm_private_dns_zone.sql.name
  virtual_network_id    = azurerm_virtual_network.application.id

  registration_enabled = false

  tags = local.tags
}