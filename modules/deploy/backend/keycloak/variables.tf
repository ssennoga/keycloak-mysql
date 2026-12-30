variable "keycloak_namespace" {
  type        = string
  description = "the namespace id which is usually the same as namespace name."
}
variable "app" {
  type        = string
  default     = "keycloak-mysql"
  description = "to be used in metadata"
}
variable "app_role" {
  type        = string
  default     = "keycloak-mysql-backend"
  description = "to be used in metadata"
}
variable "keycloak_container" {}
variable "keycloak_image_tag" {}
variable "keycloak_container_port" {
  type        = number
  default     = 8080
  description = "keycloak port"
}
variable "keycloak_service_port" {
  type        = number
  default     = 8080
  description = "port for the service of the keycloak-mysql."
}
variable "jolokia_container_port" {
  type        = number
  default     = 8778
  description = "jolokia port"
}
variable "keycloak_kc_db_url" {
  type        = string
  default     = "jdbc:mysql://192.168.0.4:3306/keycloak"
  description = "This is for populating KC_DB_URL"
}

variable "google_secret_manager_keycloak_bootstrap_admin_username_secret_data" {}
variable "google_secret_manager_keycloak_bootstrap_admin_password_secret_data" {}
variable "google_secret_manager_mysql_username_secret_data" {}
variable "google_secret_manager_mysql_database_secret_data" {}
variable "google_secret_manager_mysql_password_secret_data" {}
variable "mysql_database_ip" {
  type        = string
  default     = "192.168.0.4"
  description = "ip for the mysql kubernetes service"
}
variable "mysql_container_port" {
  type        = number
  default     = 3306
  description = "The port of the mysql db"
}
variable "keycloak_kc_hostname_admin_url" {}
variable "keycloak_kc_hostname_url" {}
variable "keycloak_replicas" {}
variable "nfs_chosen_node_zone" {}