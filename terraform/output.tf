output "admin_password" {
  sensitive = true
  value     = local.admin_password
}

output "vn_admin_password" {
  sensitive = true
  value     = local.vn_admin_password
}