output "backend_principal_id" {
  description = "Object ID of the backend managed identity"
  value       = azurerm_linux_web_app.application["backend"].identity[0].principal_id
}

output "sql_server_fqdn" {
  description = "Azure SQL Server DNS name"
  value       = azurerm_mssql_server.application.fully_qualified_domain_name
}

output "sql_database_name" {
  description = "Application database name"
  value       = azurerm_mssql_database.application.name
}