
resource "random_password" "admin_password" {
  count       = var.admin_password == null ? 1 : 0
  length      = 20
  special     = true
  min_numeric = 1
  min_upper   = 1
  min_lower   = 1
  min_special = 1
}

locals {
  admin_password = try(random_password.admin_password[0].result, var.admin_password)
}


resource "azurerm_mssql_server" "sql_server" {
  name                         = "upskill-sql-server-mkonieczny"
  resource_group_name          = var.resource_group_name
  location                     = var.location
  version                      = "12.0"
  administrator_login          = var.admin_username
  administrator_login_password = local.admin_password
  tags = {
    owner   = "mkonieczny"
    purpose = "training"
  }

}

resource "azurerm_mssql_firewall_rule" "allow_my_ip" {
  name             = "FirewallRuleAllowMyIP"
  server_id        = azurerm_mssql_server.sql_server.id
  start_ip_address = var.whitelisted_ip
  end_ip_address   = var.whitelisted_ip
}

resource "azurerm_mssql_database" "sql_db" {
  name                        = "mkonieczny_db"
  server_id                   = azurerm_mssql_server.sql_server.id
  sku_name                    = "GP_S_Gen5_1"
  max_size_gb                 = 2
  min_capacity                = 0.5
  auto_pause_delay_in_minutes = 30
  storage_account_type        = "Local"

}

resource "azurerm_private_dns_zone" "sql_pdz" {
  name                = "privatelink.database.windows.net"
  resource_group_name = var.resource_group_name
  tags = {
    owner   = "mkonieczny"
    purpose = "training"
  }
}

resource "azurerm_private_endpoint" "sql_pe" {
  name                = "sql_private_endpoint"
  location            = var.location
  resource_group_name = var.resource_group_name
  subnet_id           = azurerm_subnet.endpoint_subnet.id
  private_dns_zone_group {
    name                 = "sql_private_dns_zone_group"
    private_dns_zone_ids = [azurerm_private_dns_zone.sql_pdz.id]
  }
  private_service_connection {
    name                           = "sql_private_endpoint_connection"
    is_manual_connection           = false
    private_connection_resource_id = azurerm_mssql_server.sql_server.id
    subresource_names              = ["sqlServer"]
  }

  depends_on = [azurerm_mssql_server.sql_server]
}

# Create virtual network link
resource "azurerm_private_dns_zone_virtual_network_link" "my_terraform_vnet_link" {
  name                  = "vnet-link"
  resource_group_name   = var.resource_group_name
  private_dns_zone_name = azurerm_private_dns_zone.sql_pdz.name
  virtual_network_id    = azurerm_virtual_network.vn.id
}
