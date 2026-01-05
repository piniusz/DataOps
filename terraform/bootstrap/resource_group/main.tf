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

data "azurerm_client_config" "current" {}

variable "resource_group_name" {
    type        = string
    description = "The name of the Resource Group"
    default     = "badis-pd-mkonieczny-rg"
  
}

resource "azurerm_resource_group" "rg" {
    name     = "badis-pd-mkonieczny-rg"
    location = "westeurope"
  
}