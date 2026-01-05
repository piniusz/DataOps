variable "resource_group_name" {
  default = "badis-pd-mkonieczny-rg"

}

variable "location" {
  default = "westeurope"

}

variables "tfstate_storage_account_name" {
  default = "tfstate1ase1432sf"

}

variable "whitelisted_ip" {
  type    = string
  default = "193.28.84.20"
}

variable "admin_username" {
  type    = string
  default = "mkonieczny"
}

variable "admin_password" {
  type        = string
  description = "The administrator password of the SQL logical server."
  sensitive   = true
  default     = null
}

variable "vn_admin_password" {
  type        = string
  description = "The administrator password of the Virtual Machine."
  sensitive   = true
  default     = null
}