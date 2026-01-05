# Configure the Azure provider
terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.1.0"

    }

    random = {
      source  = "hashicorp/random"
      version = "~>3.0"
    }

  }
  backend "azurerm" {
    resource_group_name  = var.resource_group_name
    storage_account_name = var.tfstate_storage_account_name
    container_name       = "tfstate"
    key                  = "terraform.tfstate"
  }
  required_version = ">= 1.1.0"
}
provider "azurerm" {
  features {}
  subscription_id = data.azurerm_client_config.current.subscription_id
}

data "azurerm_client_config" "current" {}