# resource "azurerm_container_registry" "acr" {
#   name                = "containerRegistryMK192jf83h" # Must be globally unique
#   resource_group_name = var.resource_group_name
#   location            = var.location
#   sku                 = "Standard"
#   admin_enabled       = false
# }


# resource "azurerm_user_assigned_identity" "acr_puller" {
#   name                = "id-acr-puller"
#   resource_group_name = var.resource_group_name
#   location            = var.location
# }

# resource "azurerm_role_assignment" "acr_pull" {
#   scope                = azurerm_container_registry.acr.id
#   role_definition_name = "AcrPull"
#   principal_id         = azurerm_user_assigned_identity.acr_puller.principal_id
# }

# # 3. Output the ID (You need this for the CLI command)
# output "identity_id" {
#   value = azurerm_user_assigned_identity.acr_puller.id
# }