terraform {
  backend "azurerm" {
    container_name   = "terraform-state"
    key              = "incidentinsight.tfstate"
    use_azuread_auth = true
  }
}
