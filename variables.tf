variable "environment" {
  type        = string
  default     = "dev"
  description = "infrastructure name"
}
variable "project_id" {
  type        = string
  default     = ""
  description = "id of project in GCP eg ssensoft-dev"
}
variable "region" {
  type        = string
  default     = "us-central1"
  description = "Deployment region to host the cluster/environment in"
}
variable "google_service_account" {
  type        = string
  default     = ""
  description = "Google Service Account"
}
variable "enable_secret_manager_keycloak_credentials_setup" {
  description = "Enter [true or false] to enable/disable setup of keycloak credentials with google secret manager"
  type        = bool
}
variable "enable_keycloak_deployment" {
  description = "Enter [true or false] to enable/disable the deployment of all keycloak components."
  type        = bool
}
variable "uraccess_namespace" {}
variable "keycloak_namespace" {}
variable "kube_root_ca_crt" {
  type        = string
  description = "root ca certificate for connecting to the cluster"
}
variable "cluster_endpoint" {
  type        = string
  description = "cluster endpoint eg https://1.2.3.4"
}
variable "keycloak_container" {}
variable "keycloak_image_tag" {}
variable "google_secret_manager_mysql_password_secret_name" {}
variable "google_secret_manager_mysql_database_secret_name" {}
variable "google_secret_manager_mysql_username_secret_name" {}
variable "google_secret_manager_keycloak_bootstrap_admin_password_secret_name" {}
variable "google_secret_manager_keycloak_bootstrap_admin_username_secret_name" {}
variable "keycloak_replicas" {}
variable "mysql_database_ip" {
  description = "ip for the mysql kubernetes service"
}
variable "keycloak_kc_hostname_admin_url" {}
variable "keycloak_kc_hostname_url" {}
variable "nfs_chosen_node_zone" {}
