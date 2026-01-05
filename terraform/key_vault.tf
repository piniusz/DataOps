resource "azurerm_key_vault" "kv" {
  name                          = "upskillkvavg023k"
  location                      = var.location
  resource_group_name           = var.resource_group_name
  tenant_id                     = data.azurerm_client_config.current.tenant_id
  sku_name                      = "standard"
  public_network_access_enabled = true
  network_acls {
    virtual_network_subnet_ids = [azurerm_subnet.endpoint_subnet.id]
    default_action             = "Deny"
    bypass                     = "None"
    ip_rules                   = [var.whitelisted_ip]
  }
  tags = {
    owner   = "mkonieczny"
    purpose = "training"
  }
}



resource "azurerm_private_dns_zone" "pdz" {
  name                = "privatelink.vaultcore.azure.net"
  resource_group_name = var.resource_group_name
  tags = {
    owner   = "mkonieczny"
    purpose = "training"
  }
}

resource "azurerm_private_endpoint" "pl" {
  name                = "upskill_private_endpoint"
  location            = var.location
  resource_group_name = var.resource_group_name
  subnet_id           = azurerm_subnet.endpoint_subnet.id
  private_dns_zone_group {
    name                 = "private_dns_zone_group"
    private_dns_zone_ids = [azurerm_private_dns_zone.pdz.id]
  }
  private_service_connection {
    name                           = "kv_private_service_connection"
    is_manual_connection           = false
    private_connection_resource_id = azurerm_key_vault.kv.id
    subresource_names              = ["vault"]
  }
  tags = {
    owner   = "mkonieczny"
    purpose = "training"
  }

  depends_on = [azurerm_key_vault.kv]
}

resource "azurerm_private_dns_zone_virtual_network_link" "pdz_vn_link" {
  name                  = "upskill_pdz_vn_link"
  resource_group_name   = var.resource_group_name
  private_dns_zone_name = azurerm_private_dns_zone.pdz.name
  virtual_network_id    = azurerm_virtual_network.vn.id
  registration_enabled  = false

}


resource "azurerm_role_assignment" "vm_role_assignment" {
  scope                = azurerm_key_vault.kv.id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = azurerm_linux_virtual_machine.vm.identity[0].principal_id
}

resource "azurerm_key_vault_access_policy" "kv_access_policy" {
  key_vault_id = azurerm_key_vault.kv.id
  tenant_id    = data.azurerm_client_config.current.tenant_id
  object_id    = data.azurerm_client_config.current.object_id

  secret_permissions = [
    "Get",
    "List",
    "Set",
    "Delete",
  ]
}


resource "azurerm_key_vault_secret" "sql_admin_password" {
  name         = "sql-admin-password"
  value        = local.admin_password
  key_vault_id = azurerm_key_vault.kv.id

  depends_on = [azurerm_key_vault_access_policy.kv_access_policy]
}

resource "azurerm_key_vault_secret" "vm_admin_password" {
  name         = "vm-admin-password"
  value        = local.vn_admin_password
  key_vault_id = azurerm_key_vault.kv.id

  depends_on = [azurerm_key_vault_access_policy.kv_access_policy]
}


