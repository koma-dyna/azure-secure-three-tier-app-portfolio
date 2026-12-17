resource "azurerm_log_analytics_workspace" "application" {
  name                = "law-lab02-dev-${local.suffix}"
  location            = local.location
  resource_group_name = azurerm_resource_group.application.name

  sku               = "PerGB2018"
  retention_in_days = 30
  daily_quota_gb    = 0.1

  tags = local.tags
}

resource "azurerm_application_insights" "application" {
  name                = "appi-lab02-dev-01"
  location            = local.location
  resource_group_name = azurerm_resource_group.application.name

  application_type = "web"
  workspace_id     = azurerm_log_analytics_workspace.application.id

  tags = local.tags
}

resource "azurerm_monitor_diagnostic_setting" "application" {
  for_each = azurerm_linux_web_app.application

  name                       = "diag-${each.key}"
  target_resource_id         = each.value.id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.application.id


  enabled_log {
    category = "AppServiceHTTPLogs"
  }

  enabled_log {
    category = "AppServiceConsoleLogs"
  }
}

resource "azurerm_monitor_metric_alert" "backend_errors" {
  name                = "alert-lab02-backend-errors"
  resource_group_name = azurerm_resource_group.application.name

  scopes = [
    azurerm_linux_web_app.application["backend"].id
  ]

  description = "Backend HTTP server errors"
  severity    = 2
  frequency   = "PT1M"
  window_size = "PT5M"

  criteria {
    metric_namespace = "Microsoft.Web/sites"
    metric_name      = "Http5xx"
    aggregation      = "Total"
    operator         = "GreaterThan"
    threshold        = 5
  }

  tags = local.tags
}