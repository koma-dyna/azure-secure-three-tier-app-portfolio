resource "azurerm_private_endpoint" "backend" {
  name                = "pe-lab02-backend-01"
  location            = local.location
  resource_group_name = azurerm_resource_group.application.name
  subnet_id           = azurerm_subnet.endpoints.id

  private_service_connection {
    name                           = "psc-lab02-backend"
    private_connection_resource_id = azurerm_linux_web_app.application["backend"].id
    subresource_names              = ["sites"]
    is_manual_connection           = false
  }

  private_dns_zone_group {
    name = "appservice-dns"

    private_dns_zone_ids = [
      azurerm_private_dns_zone.appservice.id
    ]
  }

  tags = local.tags
}

resource "azurerm_private_endpoint" "sql" {
  name                = "pe-lab02-sql-01"
  location            = local.location
  resource_group_name = azurerm_resource_group.application.name
  subnet_id           = azurerm_subnet.endpoints.id

  private_service_connection {
    name                           = "psc-lab02-sql"
    private_connection_resource_id = azurerm_mssql_server.application.id
    subresource_names              = ["sqlServer"]
    is_manual_connection           = false
  }

  private_dns_zone_group {
    name = "sql-dns"

    private_dns_zone_ids = [
      azurerm_private_dns_zone.sql.id
    ]
  }

  tags = local.tags
}