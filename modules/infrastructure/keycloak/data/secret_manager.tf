data "google_secret_manager_secret_version" "keycloak-bootstrap-admin_password_secret_name" {
  provider = google
  secret   = var.google_secret_manager_keycloak_bootstrap_admin_password_secret_name
}
data "google_secret_manager_secret_version" "keycloak-bootstrap-admin_username_secret_name" {
  provider = google
  secret   = var.google_secret_manager_keycloak_bootstrap_admin_username_secret_name
}
output "keycloak_bootstrap_admin_password_secret_data" {
  value     = data.google_secret_manager_secret_version.keycloak-bootstrap-admin_password_secret_name.secret_data
  sensitive = true
}
output "keycloak_bootstrap_admin_username_secret_data" {
  value     = data.google_secret_manager_secret_version.keycloak-bootstrap-admin_username_secret_name.secret_data
  sensitive = true
}

# mysql 
data "google_secret_manager_secret_version" "mysql_database_secret_name" {
  provider = google
  secret   = var.google_secret_manager_mysql_database_secret_name
}
data "google_secret_manager_secret_version" "mysql_password_secret_name" {
  provider = google
  secret   = var.google_secret_manager_mysql_password_secret_name
}
data "google_secret_manager_secret_version" "mysql_username_secret_name" {
  provider = google
  secret   = var.google_secret_manager_mysql_username_secret_name
}
output "mysql_database_secret_data" {
  value     = data.google_secret_manager_secret_version.mysql_database_secret_name.secret_data
  sensitive = true
}
output "mysql_password_secret_data" {
  value     = data.google_secret_manager_secret_version.mysql_password_secret_name.secret_data
  sensitive = true
}
output "mysql_username_secret_data" {
  value     = data.google_secret_manager_secret_version.mysql_username_secret_name.secret_data
  sensitive = true
}