terraform {
  backend "azurerm" {
    resource_group_name  = "rg-lab01-management"
    storage_account_name = "stlabtf41654575c54d"
    container_name       = "tfstate-lab02"
    key                  = "lab02.tfstate"

    use_azuread_auth = true
    use_cli          = true
  }
}