variable "resource_group_name" {
  description = "Name of the Azure resource group for IncidentInsight."
  type        = string
}

variable "location" {
  description = "Azure region where the project resources will be created."
  type        = string
  default     = "westeurope"
}

variable "storage_account_name" {
  description = "Globally unique storage account name: 3-24 lowercase letters and numbers."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]{3,24}$", var.storage_account_name))
    error_message = "Use 3-24 lowercase letters and numbers only."
  }
}

variable "admin_cidr" {
  description = "Your public IPv4 address in CIDR format, for example 203.0.113.10/32."
  type        = string

  validation {
    condition     = can(cidrnetmask(var.admin_cidr)) && endswith(var.admin_cidr, "/32")
    error_message = "Enter one public IPv4 address ending in /32."
  }
}

variable "ssh_public_key_path" {
  description = "Path to the SSH public key used for the API VM."
  type        = string
  default     = "~/.ssh/incidentinsight_azure.pub"
}

variable "website_name" {
  description = "Name of the existing Azure App Service website."
  type        = string
}

variable "api_base_url" {
  description = "Private URL of the IncidentInsight API."
  type        = string
  sensitive   = true
}

variable "network_config" {
  description = "Private network addresses for the project."
  sensitive   = true

  type = object({
    vnet_cidr       = string
    api_subnet_cidr = string
    web_subnet_cidr = string
    api_private_ip  = string
  })
}

variable "resource_names" {
  description = "Names of the project's Azure resources."

  type = object({
    vnet           = string
    api_subnet     = string
    website_subnet = string
    api_public_ip  = string
    api_nsg        = string
    api_nic        = string
    api_vm         = string
    website_plan   = string
  })
}

variable "lb_private_ip" {
  description = "Private IP address for the API load balancer."
  type        = string
  sensitive   = true
}