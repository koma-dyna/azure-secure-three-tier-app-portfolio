resource "azurerm_mssql_server" "application" {
  name                = "sql-lab02-${local.suffix}"
  resource_group_name = azurerm_resource_group.application.name
  location            = local.location
  version             = "12.0"

  minimum_tls_version           = "1.2"
  public_network_access_enabled = false
  connection_policy             = "Proxy"

  azuread_administrator {
    login_username              = var.sql_admin_name
    object_id                   = var.sql_admin_object_id
    tenant_id                   = data.azurerm_client_config.current.tenant_id
    azuread_authentication_only = true
  }

  tags = local.tags
}

resource "azurerm_mssql_database" "application" {
  name                 = "db-lab02-assets"
  server_id            = azurerm_mssql_server.application.id
  sku_name             = "Basic"
  max_size_gb          = 2
  storage_account_type = "Local"

  tags = local.tags
}