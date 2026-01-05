# Configure the Azure provider
terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.80.0"

    }

  }
  required_version = ">= 1.1.0"
}
provider "azurerm" {
  features {}
  skip_provider_registration = true
}

variable "resource_group_name" {
    type        = string
    description = "The name of the Resource Group"
    default     = "badis-pd-mkonieczny-rg"
  
}

data "azurerm_client_config" "current" {}

resource "azurerm_storage_account" "tfstate" {
  name                     = "tfstate1ase1432sf"
  resource_group_name      = var.resource_group_name
  location                 = "westeurope"
  account_tier             = "Standard"
  account_replication_type = "LRS"
  allow_nested_items_to_be_public = false

  tags = {
    environment = "staging"
    owner       = "mkonieczny"
    purpose     = "tfstate storage"
  }
}

resource "azurerm_storage_container" "tfstate" {
  name                  = "tfstate"
  storage_account_name  = azurerm_storage_account.tfstate.name
  container_access_type = "private"
}
