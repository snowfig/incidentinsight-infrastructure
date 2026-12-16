terraform {
  backend "azurerm" {
    resource_group_name  = "rg-incidentinsight"
    storage_account_name = "snowfig0977811"
    container_name       = "terraform-state"
    key                  = "incidentinsight.tfstate"
    use_azuread_auth     = true
  }
}
