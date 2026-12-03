
variable "location" {
  description = "Azure region where resources will be created"
  type        = string
  default     = "Central India"
}

variable "resource_group_name" {
  description = "Name of the Azure resource group"
  type        = string
  default     = "rg-az104-dev"
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "Dev"
}

variable "project_name" {
  description = "Project identifier"
  type        = string
  default     = "AZ-104"
}


variable "vnet_name" {
  description = "Name of the Azure Virtual Network"
  type        = string
  default     = "vnet-az104-dev"
}

variable "vnet_address_space" {
  description = "Address space of the Virtual Network"
  type        = list(string)
  default     = ["10.0.0.0/16"]
}

variable "web_subnet_address_prefix" {
  description = "Address range for the Web subnet"
  type        = string
  default     = "10.0.1.0/24"
}

variable "app_subnet_address_prefix" {
  description = "Address range for the App subnet"
  type        = string
  default     = "10.0.2.0/24"
}

# Virtual Machine Variables

variable "vm_name" {
  description = "Name of the Linux Virtual Machine"
  type        = string
  default     = "vm-az104-web"
}

variable "vm_size" {
  description = "Size of the Linux Virtual Machine"
  type        = string
  default     = "Standard_B1s"
}

variable "admin_username" {
  description = "Linux administrator username"
  type        = string
  default     = "azureadmin"
}

variable "admin_source_ip" {
  description = "Public IP address allowed to SSH into the VM"
  type        = string
}

variable "ssh_public_key" {
  description = "SSH public key for VM authentication"
  type        = string
  sensitive   = true
}


# Storage Account Variables

variable "storage_account_name" {
  description = "Globally unique Azure Storage Account name"
  type        = string
}

variable "storage_container_name" {
  description = "Name of the Blob Storage container"
  type        = string
  default     = "documents"
}

# Azure Cost Management Variables

variable "monthly_budget_amount" {
  description = "Monthly Azure spending budget"
  type        = number
  default     = 500
}

variable "budget_contact_email" {
  description = "Email address for Azure budget notifications"
  type        = string
}

variable "admin_public_ip" {
  description = "Administrator public IPv4 address"
  type        = string
}
variable "dr_location" {
  description = "Azure Disaster Recovery region"
  type        = string
  default     = "South India"
}

variable "vmss_subnet_id" {
  description = "Existing subnet ID for VM Scale Set"
  type        = string
}

variable "ssh_public_key_path" {
  description = "Path to SSH public key"
  type        = string
  default     = "~/.ssh/az104_lab.pub"
}
variable "web_app_name" {
  description = "Globally unique Azure Web App name"
  type        = string
}

variable "container_group_name" {
  description = "Azure Container Instance name"
  type        = string
}

variable "container_dns_label" {
  description = "Globally unique DNS label for ACI"
  type        = string
}

variable "container_registry_name" {
  description = "Azure Container Registry name"
  type        = string
}

# Azure Container Registry Authentication Variables

variable "acr_client_id" {
  description = "Client ID used for ACR authentication"
  type        = string
}

variable "acr_client_secret" {
  description = "Client secret used for ACR authentication"
  type        = string
  sensitive   = true
}
