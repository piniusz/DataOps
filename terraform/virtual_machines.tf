resource "random_password" "vn_admin_password" {
  count       = var.vn_admin_password == null ? 1 : 0
  length      = 20
  special     = true
  min_numeric = 1
  min_upper   = 1
  min_lower   = 1
  min_special = 1
}

locals {
  vn_admin_password = try(random_password.vn_admin_password[0].result, var.vn_admin_password)
}

resource "azurerm_linux_virtual_machine" "vm" {
  name                            = "upskillvm"
  location                        = var.location
  resource_group_name             = var.resource_group_name
  size                            = "Standard_B1s"
  admin_username                  = var.admin_username
  admin_password                  = local.vn_admin_password
  disable_password_authentication = false
  network_interface_ids           = [azurerm_network_interface.nic.id]
  identity {
    type = "SystemAssigned"
  }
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
    owner   = "mkonieczny"
    purpose = "training"
  }
}



resource "azurerm_network_interface" "nic" {
  name                = "upskill_nic"
  location            = var.location
  resource_group_name = var.resource_group_name
  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.agents_subnet.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.vm_pip.id
  }
  tags = {
    owner   = "mkonieczny"
    purpose = "training"
  }
}

resource "azurerm_public_ip" "vm_pip" {
  name                = "upskill-pip"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags = {
    owner   = "mkonieczny"
    purpose = "training"
  }
}