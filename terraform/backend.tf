terraform {
  backend "azurerm" {
    resource_group_name  = "rg-lab01-management"
    storage_account_name = "REPLACE_WITH_STORAGE_ACCOUNT"
    container_name       = "tfstate-lab02"
    key                  = "lab02.tfstate"

    use_azuread_auth = true
    use_cli          = true
  }
}
