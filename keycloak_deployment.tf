module "keycloak_deployer" {
  source                                                              = "./modules/deploy/backend/keycloak"
  count                                                               = try(var.enable_keycloak_deployment, false) == false ? 0 : 1
  keycloak_namespace                                                  = var.keycloak_namespace
  google_secret_manager_keycloak_bootstrap_admin_username_secret_data = module.secret_manager_keycloak_credentials_setup[count.index].keycloak_bootstrap_admin_username_secret_data
  google_secret_manager_keycloak_bootstrap_admin_password_secret_data = module.secret_manager_keycloak_credentials_setup[count.index].keycloak_bootstrap_admin_password_secret_data
  google_secret_manager_mysql_database_secret_data                    = module.secret_manager_keycloak_credentials_setup[count.index].mysql_database_secret_data
  google_secret_manager_mysql_username_secret_data                    = module.secret_manager_keycloak_credentials_setup[count.index].mysql_username_secret_data
  google_secret_manager_mysql_password_secret_data                    = module.secret_manager_keycloak_credentials_setup[count.index].mysql_password_secret_data
  keycloak_container                                                  = var.keycloak_container
  keycloak_image_tag                                                  = var.keycloak_image_tag
  mysql_database_ip                                                   = var.mysql_database_ip
  keycloak_kc_hostname_admin_url                                      = var.keycloak_kc_hostname_admin_url
  keycloak_kc_hostname_url                                            = var.keycloak_kc_hostname_url
  keycloak_replicas                                                   = var.keycloak_replicas
  nfs_chosen_node_zone                                                = var.nfs_chosen_node_zone
}
output "keycloak_deployed" {
  value = module.keycloak_deployer
}