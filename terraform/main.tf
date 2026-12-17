data "azurerm_client_config" "current" {}

locals {
  location = "austriaeast"

  suffix = substr(
    sha256(data.azurerm_client_config.current.subscription_id),
    0,
    8
  )

  tags = {
    Project     = "LAB02"
    Environment = "dev"
    Owner       = "Maksym"
    CostCenter  = "Training"
    ManagedBy   = "Terraform"
  }
}

resource "azurerm_resource_group" "application" {
  name     = "rg-lab02-dev"
  location = local.location
  tags     = local.tags
}

resource "azurerm_service_plan" "application" {
  name                = "asp-lab02-dev-01"
  location            = local.location
  resource_group_name = azurerm_resource_group.application.name

  os_type  = "Linux"
  sku_name = "B1"

  tags = local.tags
}

resource "azurerm_linux_web_app" "application" {
  for_each = toset(["frontend", "backend"])

  name                      = "app-lab02-${each.key}-${local.suffix}"
  location                  = local.location
  resource_group_name       = azurerm_resource_group.application.name
  service_plan_id           = azurerm_service_plan.application.id
  virtual_network_subnet_id = azurerm_subnet.integration.id

  https_only                    = true
  public_network_access_enabled = each.key == "frontend"

  ftp_publish_basic_authentication_enabled       = false
  webdeploy_publish_basic_authentication_enabled = false

  dynamic "auth_settings_v2" {
    for_each = each.key == "frontend" ? [1] : []

    content {
      auth_enabled           = true
      runtime_version        = "~1"
      require_authentication = true
      unauthenticated_action = "RedirectToLoginPage"
      default_provider       = "azureactivedirectory"
      require_https          = true

      excluded_paths = ["/health"]

      active_directory_v2 {
        client_id = "219ad7a1-d806-4e80-b4a1-2f862e05c039"

        tenant_auth_endpoint = "https://sts.windows.net/${data.azurerm_client_config.current.tenant_id}/v2.0"

        client_secret_setting_name = "MICROSOFT_PROVIDER_AUTHENTICATION_SECRET"

        allowed_audiences = [
          "api://219ad7a1-d806-4e80-b4a1-2f862e05c039"
        ]

        allowed_applications = [
          "219ad7a1-d806-4e80-b4a1-2f862e05c039"
        ]
      }

      login {
        token_store_enabled = true
      }
    }
  }

  lifecycle {
    ignore_changes = [
      app_settings["MICROSOFT_PROVIDER_AUTHENTICATION_SECRET"]
    ]
  }

  site_config {
    always_on  = true
    ftps_state = "Disabled"

    app_command_line = each.key == "frontend" ? "gunicorn --bind 0.0.0.0:8000 app:app" : "python -m uvicorn main:app --host 0.0.0.0 --port 8000"

    health_check_path                 = "/health"
    health_check_eviction_time_in_min = 5

    application_stack {
      python_version = "3.12"
    }

    ip_restriction_default_action     = "Deny"
    scm_ip_restriction_default_action = "Deny"
    scm_use_main_ip_restriction       = true

    ip_restriction {
      name       = "Allow-Deployment-IP"
      priority   = 100
      action     = "Allow"
      ip_address = var.deployment_ip
    }
  }

  dynamic "identity" {
    for_each = each.key == "backend" ? [1] : []

    content {
      type = "SystemAssigned"
    }
  }

  app_settings = merge(
    {
      SCM_DO_BUILD_DURING_DEPLOYMENT = "true"
    },
    each.key == "frontend" ? {
      API_URL = var.backend_api_url
      } : {
      SQL_SERVER   = azurerm_mssql_server.application.fully_qualified_domain_name
      SQL_DATABASE = azurerm_mssql_database.application.name

      APPLICATIONINSIGHTS_CONNECTION_STRING = azurerm_application_insights.application.connection_string
      OTEL_SERVICE_NAME                     = "lab02-backend"
    }
  )

  tags = local.tags
}