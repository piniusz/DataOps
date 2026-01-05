resource "azurerm_virtual_network" "vn" {
  name                = "upskill_vn"
  location            = var.location
  resource_group_name = var.resource_group_name
  address_space       = ["10.0.0.0/16"]
  tags = {
    owner   = "mkonieczny"
    purpose = "training"
  }
}

resource "azurerm_subnet" "agents_subnet" {
  name                 = "agents_subnet"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.vn.name
  address_prefixes     = ["10.0.2.0/28"]

}
resource "azurerm_subnet" "endpoint_subnet" {
  name                 = "endpoints_subnet"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.vn.name
  address_prefixes     = ["10.0.3.0/24"]
  service_endpoints    = ["Microsoft.Sql", "Microsoft.KeyVault"]
}


# Letting RDP from my IP only
resource "azurerm_network_security_rule" "sr_vm" {
  name                        = "rdp_access"
  resource_group_name         = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.nsg.name
  priority                    = 110
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = 22
  source_address_prefix       = var.whitelisted_ip
  destination_address_prefix  = "*"
}

resource "azurerm_network_security_group" "nsg" {
  name                = "upskill-nsg"
  resource_group_name = var.resource_group_name
  location            = var.location
  tags = {
    owner   = "mkonieczny"
    purpose = "training"
  }
}


resource "azurerm_subnet_network_security_group_association" "nsga" {
  subnet_id                 = azurerm_subnet.endpoint_subnet.id
  network_security_group_id = azurerm_network_security_group.nsg.id

}
