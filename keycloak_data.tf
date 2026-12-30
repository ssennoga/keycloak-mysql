module "secret_manager_keycloak_credentials_setup" {
  source                                                              = "./modules/infrastructure/keycloak/data"
  count                                                               = try(var.enable_secret_manager_keycloak_credentials_setup, false) == false ? 0 : 1
  google_secret_manager_keycloak_bootstrap_admin_password_secret_name = var.google_secret_manager_keycloak_bootstrap_admin_password_secret_name
  google_secret_manager_keycloak_bootstrap_admin_username_secret_name = var.google_secret_manager_keycloak_bootstrap_admin_username_secret_name
  google_secret_manager_mysql_database_secret_name                    = var.google_secret_manager_mysql_database_secret_name
  google_secret_manager_mysql_password_secret_name                    = var.google_secret_manager_mysql_password_secret_name
  google_secret_manager_mysql_username_secret_name                    = var.google_secret_manager_mysql_username_secret_name
}
output "secret_manager_keycloak_credentials_setup" {
  value     = module.secret_manager_keycloak_credentials_setup
  sensitive = true
}