
resource "azurerm_resource_group" "az104" {
  name     = var.resource_group_name
  location = var.location

  tags = {
    Environment = var.environment
    Project     = var.project_name
    ManagedBy   = "Terraform"
  }
}


# Azure Virtual Network

resource "azurerm_virtual_network" "az104_vnet" {
  name                = var.vnet_name
  location            = var.location
  resource_group_name = azurerm_resource_group.az104.name
  address_space       = var.vnet_address_space

  tags = {
    Environment = var.environment
    Project     = var.project_name
    ManagedBy   = "Terraform"
  }
}

# Web Subnet

resource "azurerm_subnet" "web_subnet" {
  name                 = "snet-web"
  resource_group_name = azurerm_resource_group.az104.name
  virtual_network_name = azurerm_virtual_network.az104_vnet.name
  address_prefixes     = [var.web_subnet_address_prefix]
}


# Application Subnet

resource "azurerm_subnet" "app_subnet" {
  name                 = "snet-app"
 resource_group_name = azurerm_resource_group.az104.name
  virtual_network_name = azurerm_virtual_network.az104_vnet.name
  address_prefixes     = [var.app_subnet_address_prefix]
}


# Network Security Group for Web Subnet

resource "azurerm_network_security_group" "web_nsg" {
  name                = "nsg-web-az104"
  location            = var.location
  resource_group_name = azurerm_resource_group.az104.name

  tags = {
    Environment = var.environment
    Project     = var.project_name
    ManagedBy   = "Terraform"
  }
}


# Network Security Group for App Subnet

resource "azurerm_network_security_group" "app_nsg" {
  name                = "nsg-app-az104"
  location            = var.location
  resource_group_name = azurerm_resource_group.az104.name

  tags = {
    Environment = var.environment
    Project     = var.project_name
    ManagedBy   = "Terraform"
  }
}


# Associate Web NSG with Web Subnet

resource "azurerm_subnet_network_security_group_association" "web_nsg_association" {
  subnet_id                 = azurerm_subnet.web_subnet.id
  network_security_group_id = azurerm_network_security_group.web_nsg.id
}

# Associate App NSG with App Subnet

resource "azurerm_subnet_network_security_group_association" "app_nsg_association" {
  subnet_id                 = azurerm_subnet.app_subnet.id
  network_security_group_id = azurerm_network_security_group.app_nsg.id
}

# Allow SSH access to Web Subnet from trusted IP

resource "azurerm_network_security_rule" "allow_ssh" {
  name                       = "Allow-SSH-From-Admin"
  priority                   = 100
  direction                  = "Inbound"
  access                     = "Allow"
  protocol                   = "Tcp"
  source_port_range          = "*"
  destination_port_range     = "22"
  source_address_prefix      = var.admin_source_ip
  destination_address_prefix = "*"

  resource_group_name = azurerm_resource_group.az104.name
  network_security_group_name = azurerm_network_security_group.web_nsg.name
}

# Public IP for Linux Virtual Machine

resource "azurerm_public_ip" "vm_public_ip" {
  name                = "pip-az104-web"
  location            = var.location
  resource_group_name = azurerm_resource_group.az104.name
  allocation_method   = "Static"
  sku                 = "Standard"

  tags = {
    Environment = var.environment
    Project     = var.project_name
    ManagedBy   = "Terraform"
  }
}

# Network Interface Card

resource "azurerm_network_interface" "vm_nic" {
  name                = "nic-az104-web"
  location            = var.location
  resource_group_name = azurerm_resource_group.az104.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.web_subnet.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.vm_public_ip.id
  }

  tags = {
    Environment = var.environment
    Project     = var.project_name
    ManagedBy   = "Terraform"
  }
}

# Linux Virtual Machine

resource "azurerm_linux_virtual_machine" "web_vm" {
  name                = var.vm_name
  computer_name       = "vm-az104-web"
  resource_group_name = azurerm_resource_group.az104.name
  location            = var.location
  size                = var.vm_size

  admin_username = var.admin_username


  identity {
    type = "SystemAssigned, UserAssigned"

    identity_ids = [
      azurerm_user_assigned_identity.az104_vm_uai.id
    ]
  }


  network_interface_ids = [
    azurerm_network_interface.vm_nic.id
  ]

  admin_ssh_key {
    username   = var.admin_username
    public_key = var.ssh_public_key
  }

  disable_password_authentication = true

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  tags = {
    Environment = var.environment
    Project     = var.project_name
    ManagedBy   = "Terraform"
  }
}
# Azure Storage Account

resource "azurerm_storage_account" "az104_storage" {
  name                = var.storage_account_name
  resource_group_name = azurerm_resource_group.az104.name
  location            = var.location

  account_kind             = "StorageV2"
  account_tier             = "Standard"
  account_replication_type = "LRS"

  access_tier = "Hot"

  min_tls_version                 = "TLS1_2"
  https_traffic_only_enabled      = true
  allow_nested_items_to_be_public = false


  # Blob Data Protection

  blob_properties {
    versioning_enabled = true

    delete_retention_policy {
      days = 7
    }

    container_delete_retention_policy {
      days = 7
    }
  }


  tags = {
    Environment = var.environment
    Project     = var.project_name
    ManagedBy   = "Terraform"
  }
}

# Azure Blob Storage Container

resource "azurerm_storage_container" "documents" {
  name                  = var.storage_container_name
  storage_account_id    = azurerm_storage_account.az104_storage.id
  container_access_type = "private"
}


# Blob Lifecycle Management Policy

resource "azurerm_storage_management_policy" "az104_lifecycle" {
  storage_account_id = azurerm_storage_account.az104_storage.id

  rule {
    name    = "documents-lifecycle"
    enabled = true

    filters {
      prefix_match = ["documents/"]
      blob_types   = ["blockBlob"]
    }

    actions {
      base_blob {
        tier_to_cool_after_days_since_modification_greater_than = 30
        delete_after_days_since_modification_greater_than       = 365
      }
    }
  }
}

#Assign Storage Blob Data Reader to Linux VM Managed Identity

resource "azurerm_role_assignment" "vm_storage_reader" {
  scope                = azurerm_storage_account.az104_storage.id
  role_definition_name = "Storage Blob Data Reader"
  principal_id         = azurerm_linux_virtual_machine.web_vm.identity[0].principal_id
  principal_type       = "ServicePrincipal"
}

# Azure Policy: Restrict allowed Azure locations

resource "azurerm_resource_group_policy_assignment" "allowed_locations" {
  name                 = "policy-allowed-locations"
  resource_group_id    = azurerm_resource_group.az104.id
  policy_definition_id = "/providers/Microsoft.Authorization/policyDefinitions/e56962a6-4747-49cd-b67b-bf8b01975c4c"

  display_name = "Restrict resources to approved Azure locations"

  description = "Only allow resources in the configured Azure region."

  parameters = jsonencode({
    listOfAllowedLocations = {
      value = [var.location]
    }
  })
}

# Protect Storage Account from accidental deletion

resource "azurerm_management_lock" "storage_lock" {
  name       = "lock-storage-no-delete"
  scope      = azurerm_storage_account.az104_storage.id
  lock_level = "CanNotDelete"

  notes = "Protect AZ-104 lab Storage Account from accidental deletion."
}


# Log Analytics Workspace

resource "azurerm_log_analytics_workspace" "az104_law" {
  name                = "law-az104-dev"
  location            = var.location
  resource_group_name = azurerm_resource_group.az104.name

  sku               = "PerGB2018"
  retention_in_days = 30

  tags = {
    Environment = var.environment
    Project     = var.project_name
    ManagedBy   = "Terraform"
  }
}

# Azure Monitor Agent for Linux VM

resource "azurerm_virtual_machine_extension" "azure_monitor_agent" {
  name               = "AzureMonitorLinuxAgent"
  virtual_machine_id = azurerm_linux_virtual_machine.web_vm.id

  publisher            = "Microsoft.Azure.Monitor"
  type                 = "AzureMonitorLinuxAgent"
  type_handler_version = "1.0"

  auto_upgrade_minor_version = true
}

# Data Collection Rule for Linux VM

resource "azurerm_monitor_data_collection_rule" "linux_dcr" {
  name                = "dcr-az104-linux"
  resource_group_name = azurerm_resource_group.az104.name
  location            = var.location

  destinations {
    log_analytics {
      name                  = "destination-law"
      workspace_resource_id = azurerm_log_analytics_workspace.az104_law.id
    }
  }

  data_sources {
    syslog {
      name    = "linux-syslog"
      streams = ["Microsoft-Syslog"]
      facility_names = [
        "auth",
        "authpriv",
        "cron",
        "daemon",
        "kern",
        "syslog",
        "user"
      ]

      log_levels = [
        "Info",
        "Notice",
        "Warning",
        "Error",
        "Critical",
        "Alert",
        "Emergency"
      ]
    }
  }

  data_flow {
    streams      = ["Microsoft-Syslog"]
    destinations = ["destination-law"]
  }

  tags = {
    Environment = var.environment
    Project     = var.project_name
  }
}

# Associate Data Collection Rule with Linux VM

resource "azurerm_monitor_data_collection_rule_association" "linux_dcr_association" {
  name                    = "dcr-association-az104"
  target_resource_id      = azurerm_linux_virtual_machine.web_vm.id
  data_collection_rule_id = azurerm_monitor_data_collection_rule.linux_dcr.id
  depends_on = [
    azurerm_virtual_machine_extension.azure_monitor_agent
  ]

}

# Diagnostic Settings for Linux VM

resource "azurerm_monitor_diagnostic_setting" "vm_diagnostics" {
  name                       = "diag-az104-vm"
  target_resource_id         = azurerm_linux_virtual_machine.web_vm.id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.az104_law.id

  enabled_metric {
    category = "AllMetrics"
  }
}

# Azure Monitor Metric Alert for VM CPU

resource "azurerm_monitor_metric_alert" "vm_cpu_alert" {
  name                = "alert-az104-vm-high-cpu"
  resource_group_name = azurerm_resource_group.az104.name

  scopes = [
    azurerm_linux_virtual_machine.web_vm.id
  ]

  description = "Alert when VM average CPU utilization exceeds 80 percent."

  severity    = 2
  enabled     = true
  frequency   = "PT1M"
  window_size = "PT5M"

  criteria {
    metric_namespace = "Microsoft.Compute/virtualMachines"
    metric_name      = "Percentage CPU"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = 80
  }

  tags = {
    Environment = var.environment
    Project     = var.project_name
  }
}

# Azure Recovery Services Vault

resource "azurerm_recovery_services_vault" "az104_vault" {
  name                = "rsv-az104-dev"
  location            = var.location
  resource_group_name = azurerm_resource_group.az104.name

  sku               = "Standard"
  storage_mode_type = "LocallyRedundant"

  tags = {
    Environment = var.environment
    Project     = var.project_name
    ManagedBy   = "Terraform"
  }
}

# Daily Azure VM Backup Policy

resource "azurerm_backup_policy_vm" "linux_backup_policy" {
  name                = "policy-az104-linux-daily"
  resource_group_name = azurerm_resource_group.az104.name
  recovery_vault_name = azurerm_recovery_services_vault.az104_vault.name

  timezone = "UTC"

  backup {
    frequency = "Daily"
    time      = "23:00"
  }

  retention_daily {
    count = 7
  }
}

# Protect Linux VM using Azure Backup

resource "azurerm_backup_protected_vm" "web_vm_backup" {
  resource_group_name = azurerm_resource_group.az104.name
  recovery_vault_name = azurerm_recovery_services_vault.az104_vault.name

  source_vm_id     = azurerm_linux_virtual_machine.web_vm.id
  backup_policy_id = azurerm_backup_policy_vm.linux_backup_policy.id
}


# Second Virtual Network - Spoke

resource "azurerm_virtual_network" "spoke_vnet" {
  name                = "vnet-az104-spoke"
  location            = var.location
  resource_group_name = azurerm_resource_group.az104.name

  address_space = ["10.20.0.0/16"]

  tags = {
    Environment = var.environment
    Project     = var.project_name
    ManagedBy   = "Terraform"
  }
}

# Spoke Virtual Network Subnet

resource "azurerm_subnet" "spoke_subnet" {
  name                 = "snet-spoke"
 resource_group_name = azurerm_resource_group.az104.name
  virtual_network_name = azurerm_virtual_network.spoke_vnet.name

  address_prefixes = ["10.20.1.0/24"]
}

# Peering: Existing VNet to Spoke VNet

resource "azurerm_virtual_network_peering" "main_to_spoke" {
  name = "peer-main-to-spoke"

  resource_group_name = azurerm_resource_group.az104.name

  virtual_network_name      = azurerm_virtual_network.az104_vnet.name
  remote_virtual_network_id = azurerm_virtual_network.spoke_vnet.id

  allow_virtual_network_access = true
  allow_forwarded_traffic      = false
  allow_gateway_transit        = false
  use_remote_gateways          = false
}

# Peering: Spoke VNet to Existing VNet

resource "azurerm_virtual_network_peering" "spoke_to_main" {
  name = "peer-spoke-to-main"

  resource_group_name = azurerm_resource_group.az104.name

  virtual_network_name      = azurerm_virtual_network.spoke_vnet.name
  remote_virtual_network_id = azurerm_virtual_network.az104_vnet.id

  allow_virtual_network_access = true
  allow_forwarded_traffic      = false
  allow_gateway_transit        = false
  use_remote_gateways          = false
}


# Private DNS Zone for Azure Blob Storage

resource "azurerm_private_dns_zone" "blob_private_dns" {
  name                = "privatelink.blob.core.windows.net"
  resource_group_name = azurerm_resource_group.az104.name
}



# Link Private DNS Zone with Existing VNet

resource "azurerm_private_dns_zone_virtual_network_link" "blob_dns_vnet_link" {
  name = "link-blob-dns-main-vnet"

  private_dns_zone_id = azurerm_private_dns_zone.blob_private_dns.id

  virtual_network_id = azurerm_virtual_network.az104_vnet.id

  registration_enabled = false
}


# Private Endpoint for Azure Blob Storage

resource "azurerm_private_endpoint" "storage_blob_pe" {
  name                = "pe-az104-storage-blob"
  location            = var.location
  resource_group_name = azurerm_resource_group.az104.name

  subnet_id = azurerm_subnet.app_subnet.id

  private_service_connection {
    name                           = "psc-az104-storage-blob"
    private_connection_resource_id = azurerm_storage_account.az104_storage.id

    subresource_names    = ["blob"]
    is_manual_connection = false
  }

  private_dns_zone_group {
    name = "default"

    private_dns_zone_ids = [
      azurerm_private_dns_zone.blob_private_dns.id
    ]
  }

  tags = {
    Environment = var.environment
    Project     = var.project_name
    ManagedBy   = "Terraform"
  }
}


# Route Table for Spoke Subnet

resource "azurerm_route_table" "spoke_route_table" {
  name                = "rt-az104-spoke"
  location            = var.location
  resource_group_name = azurerm_resource_group.az104.name

  tags = {
    Environment = var.environment
    Project     = var.project_name
  }
}

# Custom route for Spoke VNet

resource "azurerm_route" "spoke_local_route" {
  name                = "route-spoke-local"
  resource_group_name = azurerm_resource_group.az104.name
  route_table_name    = azurerm_route_table.spoke_route_table.name

  address_prefix = "10.20.0.0/16"
  next_hop_type  = "VnetLocal"
}

# Associate Route Table with Spoke Subnet

resource "azurerm_subnet_route_table_association" "spoke_route_association" {
  subnet_id      = azurerm_subnet.spoke_subnet.id
  route_table_id = azurerm_route_table.spoke_route_table.id
}

# Allow HTTP traffic to Web VM

resource "azurerm_network_security_rule" "allow_http" {
  name      = "Allow-HTTP"
  priority  = 300
  direction = "Inbound"
  access    = "Allow"
  protocol  = "Tcp"

  source_port_range      = "*"
  destination_port_range = "80"

  source_address_prefix      = "Internet"
  destination_address_prefix = "*"

  resource_group_name          = azurerm_resource_group.az104.name
  network_security_group_name = azurerm_network_security_group.web_nsg.name
}

# Allow Azure Load Balancer health probes

resource "azurerm_network_security_rule" "allow_lb_probe" {
  name      = "Allow-Azure-LB-Probe"
  priority  = 310
  direction = "Inbound"
  access    = "Allow"
  protocol  = "Tcp"

  source_port_range      = "*"
  destination_port_range = "80"

  source_address_prefix      = "AzureLoadBalancer"
  destination_address_prefix = "*"

  resource_group_name         = azurerm_resource_group.az104.name
  network_security_group_name = azurerm_network_security_group.web_nsg.name
}

# Public IP for Azure Load Balancer

resource "azurerm_public_ip" "lb_public_ip" {
  name                = "pip-az104-lb"
  location            = var.location
  resource_group_name = azurerm_resource_group.az104.name

  allocation_method = "Static"
  sku               = "Standard"

  tags = {
    Environment = var.environment
    Project     = var.project_name
  }
}

# Azure Standard Public Load Balancer

resource "azurerm_lb" "az104_lb" {
  name                = "lb-az104-web"
  location            = var.location
  resource_group_name = azurerm_resource_group.az104.name
  sku                 = "Standard"

  frontend_ip_configuration {
    name                 = "PublicFrontend"
    public_ip_address_id = azurerm_public_ip.lb_public_ip.id
  }

  tags = {
    Environment = var.environment
    Project     = var.project_name
  }
}

# Load Balancer Backend Pool

resource "azurerm_lb_backend_address_pool" "web_backend_pool" {
  name            = "backend-pool-az104"
  loadbalancer_id = azurerm_lb.az104_lb.id
}

# Associate Linux VM NIC with Load Balancer Backend Pool

resource "azurerm_network_interface_backend_address_pool_association" "web_vm_lb_association" {
  network_interface_id    = azurerm_network_interface.vm_nic.id
  ip_configuration_name   = "internal"
  backend_address_pool_id = azurerm_lb_backend_address_pool.web_backend_pool.id
}

# Load Balancer Health Probe

resource "azurerm_lb_probe" "web_health_probe" {
  name            = "probe-az104-http"
  loadbalancer_id = azurerm_lb.az104_lb.id

  protocol            = "Http"
  port                = 80
  request_path        = "/"
  interval_in_seconds = 5
  number_of_probes    = 2
}

# Load Balancer Rule

resource "azurerm_lb_rule" "web_http_rule" {
  name            = "rule-http-az104"
  loadbalancer_id = azurerm_lb.az104_lb.id

  protocol      = "Tcp"
  frontend_port = 80
  backend_port  = 80

  frontend_ip_configuration_name = "PublicFrontend"

  backend_address_pool_ids = [
    azurerm_lb_backend_address_pool.web_backend_pool.id
  ]

  probe_id = azurerm_lb_probe.web_health_probe.id


  idle_timeout_in_minutes = 4
  load_distribution       = "Default"
}

# Dedicated Subnet for Application Gateway

resource "azurerm_subnet" "appgw_subnet" {
  name                 = "snet-application-gateway"
  resource_group_name = azurerm_resource_group.az104.name
  virtual_network_name = azurerm_virtual_network.az104_vnet.name

  address_prefixes = ["10.0.3.0/24"]
}

# Public IP for Application Gateway

resource "azurerm_public_ip" "appgw_public_ip" {
  name                = "pip-az104-appgw"
  location            = var.location
  resource_group_name = azurerm_resource_group.az104.name

  allocation_method = "Static"
  sku               = "Standard"

  tags = {
    Environment = var.environment
    Project     = var.project_name
  }
}

# Azure Application Gateway

resource "azurerm_application_gateway" "az104_appgw" {
  name                = "appgw-az104-web"
  resource_group_name = azurerm_resource_group.az104.name
  location            = var.location

  sku {
    name     = "Standard_v2"
    tier     = "Standard_v2"
    capacity = 1
  }

  gateway_ip_configuration {
    name      = "appgw-ip-config"
    subnet_id = azurerm_subnet.appgw_subnet.id
  }

  frontend_ip_configuration {
    name                 = "appgw-frontend"
    public_ip_address_id = azurerm_public_ip.appgw_public_ip.id
  }

  frontend_port {
    name = "port-80"
    port = 80
  }

  backend_address_pool {
    name = "backend-pool"
    ip_addresses = [
      azurerm_network_interface.vm_nic.private_ip_address
    ]
  }

  backend_http_settings {
    name                  = "http-settings"
    cookie_based_affinity = "Disabled"
    path                  = "/"
    port                  = 80
    protocol              = "Http"
    request_timeout       = 30
  }

  http_listener {
    name                           = "http-listener"
    frontend_ip_configuration_name = "appgw-frontend"
    frontend_port_name             = "port-80"
    protocol                       = "Http"
  }

  request_routing_rule {
    name                       = "routing-rule"
    priority                   = 100
    rule_type                  = "Basic"
    http_listener_name         = "http-listener"
    backend_address_pool_name  = "backend-pool"
    backend_http_settings_name = "http-settings"
  }

  tags = {
    Environment = var.environment
    Project     = var.project_name
    ManagedBy   = "Terraform"
  }
}

# Azure Cost Management - Resource Group Budget

resource "azurerm_consumption_budget_resource_group" "az104_budget" {
  name              = "budget-az104-monthly"
  resource_group_id = azurerm_resource_group.az104.id

  amount     = var.monthly_budget_amount
  time_grain = "Monthly"

  time_period {
    start_date = "2026-11-01T00:00:00Z"
    end_date   = "2036-11-01T00:00:00Z"
  }

  # 50% Budget Notification

  notification {
    enabled        = true
    threshold      = 50
    operator       = "GreaterThanOrEqualTo"
    threshold_type = "Actual"

    contact_emails = [
      var.budget_contact_email
    ]
  }

  # 80% Budget Notification

  notification {
    enabled        = true
    threshold      = 80
    operator       = "GreaterThanOrEqualTo"
    threshold_type = "Actual"

    contact_emails = [
      var.budget_contact_email
    ]
  }

  # 100% Budget Notification

  notification {
    enabled        = true
    threshold      = 100
    operator       = "GreaterThanOrEqualTo"
    threshold_type = "Actual"

    contact_emails = [
      var.budget_contact_email
    ]
  }
}


# Azure Blob Storage Container

resource "azurerm_storage_container" "az104_container" {
  name                  = "az104-lab-data"
  storage_account_id    = azurerm_storage_account.az104_storage.id
  container_access_type = "private"
}

# Storage Account Network Rules

resource "azurerm_storage_account_network_rules" "storage_network_rules" {
  storage_account_id = azurerm_storage_account.az104_storage.id

  default_action = "Deny"

  bypass = [
    "AzureServices"
  ]

  ip_rules = [
    var.admin_public_ip
  ]
}


# Azure File Share

resource "azurerm_storage_share" "az104_file_share" {
  name               = "az104fileshare"
  storage_account_id = azurerm_storage_account.az104_storage.id

  quota            = 10
  enabled_protocol = "SMB"
  access_tier      = "Hot"
}

# User Assigned Managed Identity

resource "azurerm_user_assigned_identity" "az104_vm_uai" {
  name                = "id-az104-web-vm"
  location            = var.location
  resource_group_name = azurerm_resource_group.az104.name

  tags = {
    Environment = var.environment
    Project     = var.project_name
    ManagedBy   = "Terraform"
  }
}

# Custom RBAC Role - Blob Read Only

resource "azurerm_role_definition" "az104_blob_reader" {
  name  = "AZ104 Blob Read Only"
  scope = azurerm_resource_group.az104.id

  description = "Allows reading Blob containers and Blob data only."

  permissions {
    actions = [
      "Microsoft.Storage/storageAccounts/blobServices/containers/read"
    ]

    data_actions = [
      "Microsoft.Storage/storageAccounts/blobServices/containers/blobs/read"
    ]

    not_actions = []

    not_data_actions = []
  }

  assignable_scopes = [
    azurerm_resource_group.az104.id
  ]
}

# Assign Custom Blob Reader Role to User Assigned Identity

resource "azurerm_role_assignment" "uai_blob_reader" {
  scope = azurerm_storage_account.az104_storage.id

  role_definition_id = azurerm_role_definition.az104_blob_reader.role_definition_resource_id

  principal_id   = azurerm_user_assigned_identity.az104_vm_uai.principal_id
  principal_type = "ServicePrincipal"
}

# Disaster Recovery Resource Group

resource "azurerm_resource_group" "dr" {
  name     = "rg-az104-dr"
  location = var.dr_location

  tags = {
    Environment = var.environment
    Project     = var.project_name
    Purpose     = "Disaster Recovery"
    ManagedBy   = "Terraform"
  }
}

# Recovery Services Vault for Azure Site Recovery

resource "azurerm_recovery_services_vault" "dr_vault" {
  name                = "rsv-az104-dr"
  location            = azurerm_resource_group.dr.location
  resource_group_name = azurerm_resource_group.dr.name

  sku = "Standard"

  tags = {
    Environment = var.environment
    Project     = var.project_name
    Purpose     = "Azure Site Recovery"
    ManagedBy   = "Terraform"
  }
}


# Azure Linux Virtual Machine Scale Set

resource "azurerm_linux_virtual_machine_scale_set" "az104_vmss" {
  name                = "vmss-az104-web"
  resource_group_name = azurerm_resource_group.az104.name
  location            = var.location

  sku       = "Standard_B1s"
  instances = 1

  admin_username                  = "azureadmin"
  disable_password_authentication = true

  upgrade_mode = "Manual"

  admin_ssh_key {
    username   = "azureadmin"
    public_key = file(pathexpand(var.ssh_public_key_path))
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  network_interface {
    name    = "vmss-az104-nic"
    primary = true

    ip_configuration {
      name      = "internal"
      primary   = true
      subnet_id = var.vmss_subnet_id
    }
  }

  tags = {
    Environment = var.environment
    Project     = var.project_name
    ManagedBy   = "Terraform"
  }

  lifecycle {
    ignore_changes = [instances]
  }
}

# VMSS Autoscaling Configuration

resource "azurerm_monitor_autoscale_setting" "az104_vmss_autoscale" {
  name                = "autoscale-az104-vmss"
  resource_group_name = azurerm_resource_group.az104.name
  location            = var.location

  target_resource_id = azurerm_linux_virtual_machine_scale_set.az104_vmss.id

  profile {
    name = "CPU-Based-Autoscaling"

    capacity {
      default = 1
      minimum = 1
      maximum = 2
    }

    # Scale Out Rule

    rule {
      metric_trigger {
        metric_name        = "Percentage CPU"
        metric_resource_id = azurerm_linux_virtual_machine_scale_set.az104_vmss.id

        time_grain       = "PT1M"
        statistic        = "Average"
        time_window      = "PT5M"
        time_aggregation = "Average"

        operator  = "GreaterThan"
        threshold = 70
      }

      scale_action {
        direction = "Increase"
        type      = "ChangeCount"
        value     = "1"
        cooldown  = "PT5M"
      }
    }

    # Scale In Rule

    rule {
      metric_trigger {
        metric_name        = "Percentage CPU"
        metric_resource_id = azurerm_linux_virtual_machine_scale_set.az104_vmss.id

        time_grain       = "PT1M"
        statistic        = "Average"
        time_window      = "PT5M"
        time_aggregation = "Average"

        operator  = "LessThan"
        threshold = 30
      }

      scale_action {
        direction = "Decrease"
        type      = "ChangeCount"
        value     = "1"
        cooldown  = "PT5M"
      }
    }
  }
}

# Azure Linux App Service Plan

resource "azurerm_service_plan" "az104_app_plan" {
  name                = "asp-az104-linux"
  resource_group_name = azurerm_resource_group.az104.name
  location            = var.location

  os_type  = "Linux"
  sku_name = "S1"

  tags = {
    Environment = var.environment
    Project     = var.project_name
    ManagedBy   = "Terraform"
  }
}

# Azure Linux Web App

resource "azurerm_linux_web_app" "az104_web_app" {
  name                = var.web_app_name
  resource_group_name = azurerm_resource_group.az104.name
  location            = var.location

  service_plan_id = azurerm_service_plan.az104_app_plan.id

  https_only = true

  site_config {
    always_on = true

    minimum_tls_version = "1.2"

    application_stack {
      python_version = "3.12"
    }
  }

  app_settings = {
    "ENVIRONMENT"  = var.environment
    "PROJECT_NAME" = var.project_name
  }

  identity {
    type = "SystemAssigned"
  }

  tags = {
    Environment = var.environment
    Project     = var.project_name
    ManagedBy   = "Terraform"
  }
}

# Linux Web App Staging Slot

resource "azurerm_linux_web_app_slot" "staging" {
  name           = "staging"
  app_service_id = azurerm_linux_web_app.az104_web_app.id

  https_only = true

  site_config {
    always_on = true

    application_stack {
      python_version = "3.12"
    }
  }

  app_settings = {
    "ENVIRONMENT" = "Staging"
  }

  tags = {
    Environment = "Staging"
    Project     = var.project_name
  }
}

# Azure Container Instance

resource "azurerm_container_group" "az104_aci" {
  name                = var.container_group_name
  location            = var.location
  resource_group_name = azurerm_resource_group.az104.name

  os_type         = "Linux"
  ip_address_type = "Public"
  dns_name_label  = var.container_dns_label

  restart_policy = "Always"

  container {
    name   = "az104-web-container"
    image  = "mcr.microsoft.com/azuredocs/aci-helloworld:latest"
    cpu    = 1
    memory = 1.5

    ports {
      port     = 80
      protocol = "TCP"
    }

    environment_variables = {
      ENVIRONMENT = var.environment
      PROJECT     = var.project_name
    }
  }

  exposed_port {
    port     = 80
    protocol = "TCP"
  }

  tags = {
    Environment = var.environment
    Project     = var.project_name
    ManagedBy   = "Terraform"
  }
}

# Azure Container Registry

resource "azurerm_container_registry" "az104_acr" {

  name                = var.container_registry_name
  resource_group_name = azurerm_resource_group.az104.name
  location            = var.location

  sku           = "Basic"
  admin_enabled = false

  tags = {
    Environment = var.environment
    Project     = var.project_name
    ManagedBy   = "Terraform"
  }
}

# Deploy Private ACR Image to Azure Container Instances

resource "azurerm_container_group" "az104_private_aci" {

  name                = "aci-az104-private"
  location            = var.location
  resource_group_name = azurerm_resource_group.az104.name

  os_type         = "Linux"
  ip_address_type = "Public"
  dns_name_label  = "az104ankushprivate2026"
  restart_policy  = "Always"

  image_registry_credential {
    server = azurerm_container_registry.az104_acr.login_server
    username = var.acr_client_id
    password = var.acr_client_secret
  }

  container {
    name   = "az104-private-web"
    image = "${azurerm_container_registry.az104_acr.login_server}/az104-web-demo:v1"
    cpu    = 1
    memory = 1.5

    ports {
      port     = 80
      protocol = "TCP"
    }
  }

  tags = {
    Environment = var.environment
    Project     = var.project_name
    ManagedBy   = "Terraform"
  }
}

