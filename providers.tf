# https://cloud.google.com/blog/topics/developers-practitioners/using-google-cloud-service-account-impersonation-your-terraform-code
provider "google" {
  alias = "impersonation"
  scopes = [
    "https://www.googleapis.com/auth/cloud-platform",
    "https://www.googleapis.com/auth/userinfo.email"
  ]
}
provider "google" {
  project         = var.project_id
  region          = var.region
  access_token    = data.google_service_account_access_token.default_sa_access_token.access_token
  request_timeout = "60s"
}
data "google_service_account_access_token" "default_sa_access_token" {
  provider               = google.impersonation
  scopes                 = ["userinfo-email", "cloud-platform"]
  target_service_account = var.google_service_account
  lifetime               = "1200s"
}


provider "helm" {
  kubernetes {
    host                   = try(var.cluster_endpoint, null)
    token                  = data.google_service_account_access_token.default_sa_access_token.access_token
    cluster_ca_certificate = try(base64decode(var.kube_root_ca_crt), null)
    insecure               = true
  }
}

provider "kubernetes" {
  host                   = try(var.cluster_endpoint, null)
  token                  = data.google_service_account_access_token.default_sa_access_token.access_token
  cluster_ca_certificate = try(base64decode(var.kube_root_ca_crt), null)
  # prevent: x509: certificate signed by unknown authority since we know cert is cluster created
  insecure = true
}