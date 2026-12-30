# Terraform - infrascture as code

- [How Modules are Structured](#how-are-modules-structured)
  * [Terraform Root Module](#terraform-root-module)
  * [Terraform Sub Module](#terraform-sub-module)
- [Pushing images to google registry](#pushing-images-to-google-registry)
- [Pulling Images in the Cluster](#pulling-images-in-the-cluster)
- [Running Container Images in the Cluster](#running-container-images-in-the-cluster)
- [Configuring the terraform backend](#configuring-the-terraform-backend)
  * [Various terraform backend configurations](#various-backend-configurations)
  * [Initialize specific remote backend states](#initialize-with-specific-remote-backend-states)
  * [Various backend remote states](#various-terraform-states)
  * [Formating Terraform](#formating-terraform)

### modules

The way [module are organized](#how-are-modules-structured) is meant to help with scalability and maintainability.
* define local values in a `locals` block instead of using input variables. This is intended to prevent accidental overriding of module
values by users of these various modules which users may be using input values. That also ensures that the same values are not hardcoded 
in multiple places(which would make them hard to re-use or maintain). Use `locals` to assign a nmae to any Terraform expression and use that throughout the
respective module.  These `locals` names are only visible within the module and will not be overriden from outside the module.
* path.module: file system path of the module where expression is defined
* basename: function takes string containing file system path and removes all except last portion of it.

### root module file structure

This repository is structured to ensure best practices for writing terraform code ensuring re-usability, composability and specialized (modules generally
handle one thing only). The goals are to make it scalable, flexible and maintanable.

The [main module](#terraform-root-module) these files

| File             | Content    |
|----------------  |------------|
| main.tf          |  contains the version requirements, for providers and data sources if needed. |
| variables.tf     |  contains the input variables for the whole module.  |
| output.tf        |  contains the output variables for the whole module          |
| resourcename.tf  |  contains the call to the resource creation logic.  This will call the sub module with all the parameters needed for the particular resource you want to deploy, inside the /module/resource folder. When there are a lot of resources of the same type, they can be grouped into a subdirectory (for instance; all related network-related resources are under `module/networkking`) |
| README.md        |  short description of the features.          |

### sub modules file structure 

For each [sub module](#terraform-sub-module) directory, the files are as follow:

| File             | Content    |
|----------------  |------------|
| main.tf          |  contains the version requirements, for providers and data sources if needed. |
| variables.tf     |  contains the input variables for the whole module.  |
| output.tf        |  contains the output variables for the whole module          |
| diagnostics.tf   |  contains the call to the diagnotistics and operations logs features for the resources created in the module.  This will be called by external diagnostics module using the arguments passed in tvars. |
| README.md        |  short description of the features.          |

### About security hardening with OpenID Connect

OpenID Connect allows your workflows to exchange [short-lived tokens](https://docs.github.com/en/actions/deployment/security-hardening-your-deployments/about-security-hardening-with-openid-connect) directly from your cloud provider.

### [Configuring the terraform backend](#configuring-the-terraform-backend)
- Default Backend
If a configuration includes no backend block, Terraform defaults to using the local backend, which stores state as a plain file in the current working directory.

- Initialization
When you change a backend's configuration, you must run terraform init again to validate and configure the backend before you can perform any plans, applies, or state operations.
- Read more about backend from this [link](https://developer.hashicorp.com/terraform/language/settings/backends/configuration#credentials-and-sensitive-data) attached.

#### Sample terraform init for creating a cluster state

The following configuration options are supported:

- `bucket` - (Required) The name of the GCS bucket. This name must be globally unique. For more information, see Bucket Naming Guidelines.
- `credentials` / GOOGLE_BACKEND_CREDENTIALS / GOOGLE_CREDENTIALS - (Optional) Local path to Google Cloud Platform account credentials in JSON format. If unset, Google Application Default Credentials are used. The provided credentials must have Storage Object Admin role on the bucket. Warning: if using the Google Cloud Platform provider as well, it will also pick up the GOOGLE_CREDENTIALS environment variable.
- `impersonate_service_account` - (Optional) The service account to impersonate for accessing the State Bucket. You must have roles/iam.serviceAccountTokenCreator role on that account for the impersonation to succeed. If you are using a delegation chain, you can specify that using the impersonate_service_account_delegates field. Alternatively, this can be specified using the GOOGLE_IMPERSONATE_SERVICE_ACCOUNT environment variable.
- `impersonate_service_account_delegates` - (Optional) The delegation chain for an impersonating a service account as described here.
- `access_token` - (Optional) A temporary [OAuth 2.0 access token] obtained from the Google Authorization server, i.e. the Authorization: Bearer token used to authenticate HTTP requests to GCP APIs. This is an alternative to credentials. If both are specified, access_token will be used over the credentials field.
- `prefix` - (Optional) GCS prefix inside the bucket. Named states for workspaces are stored in an object called <prefix>/<name>.tfstate.
- `encryption_key` / GOOGLE_ENCRYPTION_KEY - (Optional) A 32 byte base64 encoded 'customer supplied encryption key' used to encrypt all state. For more information see Customer Supplied Encryption Keys.

### [Various terraform backend configurations](#various-backend-configurations)
```shell
terraform init \
    -backend-config="bucket=${project_id_prefix}-${ENVIRONMENT}-state-tf" \
    -backend-config="prefix=deploy/keycloak"
```
```shell
terraform init \
    -backend-config="bucket=ssensoft-dev-state-tf" \
    -backend-config="prefix=deploy/keycloak"
```

### [Initialize specific remote backend states](#initialize-with-specific-remote-backend-states)
```shell
terraform init -reconfigure \
    -backend-config="bucket=ssensoft-dev-state-tf" \
    -backend-config="prefix=deploy/keycloak"
Initializing modules...

Initializing the backend...

Successfully configured the backend "gcs"! Terraform will automatically
use this backend unless the backend configuration changes.

Initializing provider plugins...
- Reusing previous version of hashicorp/google-beta from the dependency lock file
- Reusing previous version of hashicorp/kubernetes from the dependency lock file
- Reusing previous version of hashicorp/random from the dependency lock file
- Reusing previous version of hashicorp/null from the dependency lock file
- Reusing previous version of hashicorp/external from the dependency lock file
- Reusing previous version of hashicorp/http from the dependency lock file
- Reusing previous version of hashicorp/helm from the dependency lock file
- Reusing previous version of hashicorp/google from the dependency lock file
- Using previously-installed hashicorp/http v1.2.0
- Using previously-installed hashicorp/helm v2.3.0
- Using previously-installed hashicorp/google v3.64.0
- Using previously-installed hashicorp/google-beta v3.64.0
- Using previously-installed hashicorp/kubernetes v1.13.4
- Using previously-installed hashicorp/random v3.4.3
- Using previously-installed hashicorp/null v3.1.1
- Using previously-installed hashicorp/external v2.2.2

Terraform has been successfully initialized!

You may now begin working with Terraform. Try running "terraform plan" to see
any changes that are required for your infrastructure. All Terraform commands
should now work.

If you ever set or change modules or backend configuration for Terraform,
rerun this command to reinitialize your working directory. If you forget, other
commands will detect it and remind you to do so if necessary.
```
### [Various backend remote states](#various-terraform-states)
```shell
terraform init \
    -backend-config="bucket=ssensoft-dev-state-tf" \
    -backend-config="prefix=deploy/keycloak"
```
- Switch from one backend to another in the same shell run command below otherwise you get an error.
  If you wish to store the current configuration with no changes to the state, use
  `terraform init -reconfigure`.

- The -reconfigure argument to terraform init tells Terraform to entirely ignore the working directory's current backend configuration and to re-initialize with only what's in the backend block in your root module.

### [Kubernetes Deployments](#kubernetes-deployments)
```shell
terraform init -reconfigure \
    -backend-config="bucket=ssensoft-dev-state-tf" \
    -backend-config="prefix=deploy/keycloak"
```

### Migrating state
- If you change the state without the `reconfigure` flag you will get the error below.
```shell
Error: Backend configuration changed
A change in the backend configuration has been detected, which may require migrating existing state.
```
- If you wish to attempt automatic migration of the state, use `terraform init -migrate-state`.

### [Formating Terraform](#formating-terraform)
To format run command below in the folder with files you want to format
```shell
terraform fmt
```
```shell
terraform plan -var="google_service_account=cicd-404@ssensoft-dev.iam.gserviceaccount.com" -var="project_id=ssensoft-dev" 
```
output:

```shell
data.google_service_account_access_token.default_sa_access_token: Reading...
data.google_service_account_access_token.default_sa_access_token: Read complete after 1s [id=projects/-/serviceAccounts/cicd-404@ssensoft-dev.iam.gserviceaccount.com]
module.secret_manager_postgresql_setup[0].data.google_secret_manager_secret_version.postgresql_password_secret_name: Reading...
module.secret_manager_postgresql_setup[0].data.google_secret_manager_secret_version.postgresql_database_secret_name: Reading...
module.secret_manager_postgresql_setup[0].data.google_secret_manager_secret_version.postgresql_username_secret_name: Reading...
module.secret_manager_microcks_json_creator[0].data.google_secret_manager_secret_version.keycloak_admin_username_secret_name: Reading...
module.secret_manager_microcks_json_creator[0].data.google_secret_manager_secret_version.microcks_realm_sample: Reading...
module.secret_manager_microcks_json_creator[0].data.google_secret_manager_secret_version.keycloak_admin_password_secret_name: Reading...
module.secret_manager_postgresql_setup[0].data.google_secret_manager_secret_version.postgresql_password_secret_name: Read complete after 1s [id=projects/819780835284/secrets/uraccess-postgresql-password/versions/1]
module.secret_manager_microcks_json_creator[0].data.google_secret_manager_secret_version.microcks_realm_sample: Read complete after 1s [id=projects/819780835284/secrets/microcks-realm-sample-json-dev/versions/1]
module.secret_manager_microcks_json_creator[0].data.google_secret_manager_secret_version.keycloak_admin_password_secret_name: Read complete after 1s [id=projects/819780835284/secrets/uraccess-keycloak-admin-password/versions/1]
module.secret_manager_postgresql_setup[0].data.google_secret_manager_secret_version.postgresql_database_secret_name: Read complete after 1s [id=projects/819780835284/secrets/uraccess-postgresql-database/versions/1]
module.secret_manager_microcks_json_creator[0].data.google_secret_manager_secret_version.keycloak_admin_username_secret_name: Read complete after 1s [id=projects/819780835284/secrets/uraccess-keycloak-admin-username/versions/1]
module.secret_manager_postgresql_setup[0].data.google_secret_manager_secret_version.postgresql_username_secret_name: Read complete after 1s [id=projects/819780835284/secrets/uraccess-postgresql-username/versions/1]

Terraform used the selected providers to generate the following execution plan. Resource actions are indicated with the following symbols:
  + create

Terraform will perform the following actions:

  # module.keycloak_deployer[0].kubernetes_service.keycloak-service will be created
  + resource "kubernetes_service" "keycloak-service" {
      + id                     = (known after apply)
      + status                 = (known after apply)
      + wait_for_load_balancer = true

      + metadata {
          + annotations      = {
              + "networking.gke.io/load-balancer-type" = "Internal"
            }
          + generation       = (known after apply)
          + name             = "keycloak"
          + namespace        = "keycloak"
          + resource_version = (known after apply)
          + uid              = (known after apply)
        }

      + spec {
          + allocate_load_balancer_node_ports = true
          + cluster_ip                        = (known after apply)
          + cluster_ips                       = (known after apply)
          + external_traffic_policy           = (known after apply)
          + health_check_node_port            = (known after apply)
          + internal_traffic_policy           = (known after apply)
          + ip_families                       = (known after apply)
          + ip_family_policy                  = (known after apply)
          + publish_not_ready_addresses       = false
          + selector                          = {
              + "app"  = "keycloak"
              + "role" = "keycloak-backend"
            }
          + session_affinity                  = "None"
          + type                              = "ClusterIP"

          + port {
              + node_port   = (known after apply)
              + port        = 18080
              + protocol    = "TCP"
              + target_port = "8080"
            }

          + session_affinity_config {
              + client_ip {
                  + timeout_seconds = (known after apply)
                }
            }
        }
    }

  # module.keycloak_deployer[0].kubernetes_stateful_set_v1.keycloak-sso-deployment will be created
  + resource "kubernetes_stateful_set_v1" "keycloak-sso-deployment" {
      + id               = (known after apply)
      + wait_for_rollout = true

      + metadata {
          + generation       = (known after apply)
          + labels           = {
              + "app"  = "keycloak"
              + "role" = "keycloak-backend"
            }
          + name             = "keycloak"
          + namespace        = "keycloak"
          + resource_version = (known after apply)
          + uid              = (known after apply)
        }

      + spec {
          + pod_management_policy  = (known after apply)
          + replicas               = "1"
          + revision_history_limit = (known after apply)
          + service_name           = "keycloak"

          + persistent_volume_claim_retention_policy {
              + when_deleted = (known after apply)
              + when_scaled  = (known after apply)
            }

          + selector {
              + match_labels = {
                  + "app"  = "keycloak"
                  + "role" = "keycloak-backend"
                }
            }

          + template {
              + metadata {
                  + generation       = (known after apply)
                  + labels           = {
                      + "app"  = "keycloak"
                      + "role" = "keycloak-backend"
                    }
                  + name             = (known after apply)
                  + resource_version = (known after apply)
                  + uid              = (known after apply)
                }

              + spec {
                  + automount_service_account_token  = true
                  + dns_policy                       = "ClusterFirst"
                  + enable_service_links             = true
                  + host_ipc                         = false
                  + host_network                     = false
                  + host_pid                         = false
                  + hostname                         = (known after apply)
                  + node_name                        = (known after apply)
                  + restart_policy                   = "Always"
                  + scheduler_name                   = (known after apply)
                  + service_account_name             = (known after apply)
                  + share_process_namespace          = false
                  + termination_grace_period_seconds = 900

                  + container {
                      + args                       = [
                          + "start-dev --import-realm",
                        ]
                      + image                      = "quay.io/keycloak/keycloak:21.1.1"
                      + image_pull_policy          = "Always"
                      + name                       = "keycloak-image"
                      + stdin                      = false
                      + stdin_once                 = false
                      + termination_message_path   = "/dev/termination-log"
                      + termination_message_policy = (known after apply)
                      + tty                        = false

                      + env {
                          + name  = "KEYCLOAK_ADMIN"
                          + value = (sensitive)
                        }
                      + env {
                          + name  = "KEYCLOAK_ADMIN_PASSWORD"
                          + value = (sensitive)
                        }
                      + env {
                          + name  = "KEYCLOAK_IMPORT"
                          + value = "/opt/keycloak/data/import/microcks-realm-sample.json"
                        }
                      + env {
                          + name  = "KC_HOSTNAME_ADMIN_URL"
                          + value = "https://keycloak.uraccess.com"
                        }
                      + env {
                          + name  = "KC_HOSTNAME_URL"
                          + value = "https://keycloak.uraccess.com"
                        }
                      + env {
                          + name = "INTERNAL_POD_IP"

                          + value_from {

                              + field_ref {
                                  + api_version = "v1"
                                  + field_path  = "status.podIP"
                                }
                            }
                        }
                      + env {
                          + name  = "OPERATING_MODE"
                          + value = "clustered"
                        }
                      + env {
                          + name  = "KC_DB"
                          + value = "postgres"
                        }
                      + env {
                          + name  = "KC_DB_USER"
                          + value = (sensitive)
                        }
                      + env {
                          + name  = "KC_DB_PASSWORD"
                          + value = (sensitive)
                        }
                      + env {
                          + name  = "KC_DB_PASSWORD"
                          + value = (sensitive)
                        }
                      + env {
                          + name  = "KC_DB_URL_HOST"
                          + value = "1.0.0.0"
                        }
                      + env {
                          + name  = "KC_PROXY"
                          + value = "edge"
                        }

                      + port {
                          + container_port = 8080
                          + protocol       = "TCP"
                        }
                      + port {
                          + container_port = 8778
                          + protocol       = "TCP"
                        }

                      + resources {
                          + limits   = {
                              + "cpu"    = "1000m"
                              + "memory" = "1Gi"
                            }
                          + requests = {
                              + "cpu"    = "500m"
                              + "memory" = "768Mi"
                            }
                        }

                      + security_context {
                          + allow_privilege_escalation = true
                          + privileged                 = false
                          + read_only_root_filesystem  = false
                        }

                      + volume_mount {
                          + mount_path        = "/opt/keycloak/data/import"
                          + mount_propagation = "None"
                          + name              = "keycloak-volume"
                          + read_only         = false
                        }
                    }

                  + image_pull_secrets {
                      + name = (known after apply)
                    }

                  + readiness_gate {
                      + condition_type = (known after apply)
                    }

                  + volume {
                      + name = "keycloak-volume"

                      + secret {
                          + default_mode = "0644"
                          + secret_name  = "keycloak-realm-sample-json-dev"

                          + items {
                              + key  = "microcks-realm-sample.json"
                              + path = "microcks-realm-sample.json"
                            }
                        }
                    }
                }
            }
        }
    }

  # module.postgresql_deployer[0].kubernetes_service.keycloak_postgresql-service will be created
  + resource "kubernetes_service" "keycloak_postgresql-service" {
      + id                     = (known after apply)
      + status                 = (known after apply)
      + wait_for_load_balancer = true

      + metadata {
          + annotations      = {
              + "networking.gke.io/load-balancer-type" = "Internal"
            }
          + generation       = (known after apply)
          + name             = "postgresql"
          + namespace        = "keycloak"
          + resource_version = (known after apply)
          + uid              = (known after apply)
        }

      + spec {
          + allocate_load_balancer_node_ports = true
          + cluster_ip                        = (known after apply)
          + cluster_ips                       = (known after apply)
          + external_traffic_policy           = (known after apply)
          + health_check_node_port            = (known after apply)
          + internal_traffic_policy           = (known after apply)
          + ip_families                       = (known after apply)
          + ip_family_policy                  = (known after apply)
          + publish_not_ready_addresses       = false
          + selector                          = {
              + "app"  = "keycloak"
              + "role" = "keycloak-backend"
            }
          + session_affinity                  = "None"
          + type                              = "ClusterIP"

          + port {
              + node_port   = (known after apply)
              + port        = 5432
              + protocol    = "TCP"
              + target_port = "5432"
            }

          + session_affinity_config {
              + client_ip {
                  + timeout_seconds = (known after apply)
                }
            }
        }
    }

  # module.postgresql_deployer[0].kubernetes_stateful_set_v1.keycloak-postgresql-deployment will be created
  + resource "kubernetes_stateful_set_v1" "keycloak-postgresql-deployment" {
      + id               = (known after apply)
      + wait_for_rollout = true

      + metadata {
          + generation       = (known after apply)
          + labels           = {
              + "app"  = "keycloak"
              + "role" = "keycloak-backend"
            }
          + name             = "postgresql"
          + namespace        = "keycloak"
          + resource_version = (known after apply)
          + uid              = (known after apply)
        }

      + spec {
          + pod_management_policy  = (known after apply)
          + replicas               = "1"
          + revision_history_limit = (known after apply)
          + service_name           = "postgresql"

          + persistent_volume_claim_retention_policy {
              + when_deleted = (known after apply)
              + when_scaled  = (known after apply)
            }

          + selector {
              + match_labels = {
                  + "app"  = "keycloak"
                  + "role" = "keycloak-backend"
                }
            }

          + template {
              + metadata {
                  + generation       = (known after apply)
                  + labels           = {
                      + "app"  = "keycloak"
                      + "role" = "keycloak-backend"
                    }
                  + name             = (known after apply)
                  + resource_version = (known after apply)
                  + uid              = (known after apply)
                }

              + spec {
                  + automount_service_account_token  = true
                  + dns_policy                       = "ClusterFirst"
                  + enable_service_links             = true
                  + host_ipc                         = false
                  + host_network                     = false
                  + host_pid                         = false
                  + hostname                         = (known after apply)
                  + node_name                        = (known after apply)
                  + restart_policy                   = "Always"
                  + scheduler_name                   = (known after apply)
                  + service_account_name             = (known after apply)
                  + share_process_namespace          = false
                  + termination_grace_period_seconds = 60

                  + container {
                      + image                      = "centos/postgresql-95-centos7:latest"
                      + image_pull_policy          = "IfNotPresent"
                      + name                       = "postgresql-image"
                      + stdin                      = false
                      + stdin_once                 = false
                      + termination_message_path   = "/dev/termination-log"
                      + termination_message_policy = (known after apply)
                      + tty                        = false

                      + env {
                          + name  = "POSTGRESQL_DATABASE"
                          + value = (sensitive)
                        }
                      + env {
                          + name  = "POSTGRESQL_USER"
                          + value = (sensitive)
                        }
                      + env {
                          + name  = "POSTGRESQL_PASSWORD"
                          + value = (sensitive)
                        }
                      + env {
                          + name  = "POSTGRESQL_MAX_CONNECTIONS"
                          + value = "100"
                        }
                      + env {
                          + name  = "POSTGRESQL_SHARED_BUFFERS"
                          + value = "12MB"
                        }

                      + liveness_probe {
                          + failure_threshold     = 3
                          + initial_delay_seconds = 30
                          + period_seconds        = 10
                          + success_threshold     = 1
                          + timeout_seconds       = 1

                          + tcp_socket {
                              + port = "5432"
                            }
                        }

                      + port {
                          + container_port = 5432
                          + protocol       = "TCP"
                        }

                      + readiness_probe {
                          + failure_threshold     = 3
                          + initial_delay_seconds = 5
                          + period_seconds        = 10
                          + success_threshold     = 1
                          + timeout_seconds       = 1

                          + exec {
                              + command = [
                                  + "/bin/sh",
                                  + "-i",
                                  + "-c",
                                  + "psql 127.0.0.1 -U keycloak -q -d keycloak -c SELECT 1",
                                ]
                            }
                        }

                      + resources {
                          + limits   = {
                              + "cpu"    = "1000m"
                              + "memory" = "1Gi"
                            }
                          + requests = {
                              + "cpu"    = "500m"
                              + "memory" = "768Mi"
                            }
                        }

                      + volume_mount {
                          + mount_path        = "/var/lib/pgsql/data"
                          + mount_propagation = "None"
                          + name              = "keycloak-postgresql-data"
                          + read_only         = false
                        }
                    }

                  + image_pull_secrets {
                      + name = (known after apply)
                    }

                  + readiness_gate {
                      + condition_type = (known after apply)
                    }

                  + security_context {
                      + fs_group     = "26"
                      + run_as_group = "26"
                      + run_as_user  = "26"
                    }

                  + volume {
                      + name = "keycloak-postgresql-data"

                      + persistent_volume_claim {
                          + claim_name = "keycloak-postgresql-rw-once-persistent-volume-claim"
                          + read_only  = false
                        }
                    }
                }
            }
        }
    }

  # module.secret_manager_microcks_file_creator_secret[0].kubernetes_secret.json_files will be created
  + resource "kubernetes_secret" "json_files" {
      + data                           = (sensitive value)
      + id                             = (known after apply)
      + type                           = "Opaque"
      + wait_for_service_account_token = true

      + metadata {
          + generation       = (known after apply)
          + name             = "microcks-realm-sample-json-dev"
          + namespace        = "microcks"
          + resource_version = (known after apply)
          + uid              = (known after apply)
        }
    }

Plan: 5 to add, 0 to change, 0 to destroy.

Changes to Outputs:
  + keycloak_deployed                                           = []
  + kubernetes_microcks_realm_sample_secret_creator_secret_name = (sensitive value)
  + postgresql_deployed                                         = []
  + secret_manager_microcks_json_data_creator                   = (sensitive value)
  + secret_manager_progresql_setup                              = (sensitive value)
```
### [Deploy Postgresql Only](#deploy-only-postgresql)
It is better to decouple the systems and deploy one at a time so that things like databases are ready when accessed by other services.

```shell
terraform plan -var="google_service_account=cicd-404@ssensoft-dev.iam.gserviceaccount.com" -var="project_id=ssensoft-dev"  
data.google_service_account_access_token.default_sa_access_token: Reading...
data.google_service_account_access_token.default_sa_access_token: Read complete after 1s [id=projects/-/serviceAccounts/cicd-404@ssensoft-dev.iam.gserviceaccount.com]
module.secret_manager_microcks_json_creator[0].data.google_secret_manager_secret_version.keycloak_admin_username_secret_name: Reading...
module.secret_manager_postgresql_setup[0].data.google_secret_manager_secret_version.postgresql_password_secret_name: Reading...
module.secret_manager_microcks_json_creator[0].data.google_secret_manager_secret_version.keycloak_admin_password_secret_name: Reading...
module.secret_manager_postgresql_setup[0].data.google_secret_manager_secret_version.postgresql_username_secret_name: Reading...
module.secret_manager_microcks_json_creator[0].data.google_secret_manager_secret_version.microcks_realm_sample: Reading...
module.secret_manager_postgresql_setup[0].data.google_secret_manager_secret_version.postgresql_database_secret_name: Reading...
module.secret_manager_microcks_json_creator[0].data.google_secret_manager_secret_version.keycloak_admin_password_secret_name: Read complete after 1s [id=projects/819780835284/secrets/uraccess-keycloak-admin-password/versions/1]
module.secret_manager_postgresql_setup[0].data.google_secret_manager_secret_version.postgresql_username_secret_name: Read complete after 1s [id=projects/819780835284/secrets/uraccess-postgresql-username/versions/1]
module.secret_manager_microcks_json_creator[0].data.google_secret_manager_secret_version.microcks_realm_sample: Read complete after 1s [id=projects/819780835284/secrets/keycloak-realm-sample-json-dev/versions/1]
module.secret_manager_postgresql_setup[0].data.google_secret_manager_secret_version.postgresql_password_secret_name: Read complete after 1s [id=projects/819780835284/secrets/uraccess-postgresql-password/versions/2]
module.secret_manager_postgresql_setup[0].data.google_secret_manager_secret_version.postgresql_database_secret_name: Read complete after 1s [id=projects/819780835284/secrets/uraccess-postgresql-database/versions/1]
module.secret_manager_microcks_json_creator[0].data.google_secret_manager_secret_version.keycloak_admin_username_secret_name: Read complete after 1s [id=projects/819780835284/secrets/uraccess-keycloak-admin-username/versions/1]
module.secret_manager_microcks_file_creator_secret[0].kubernetes_secret.json_files: Refreshing state... [id=keycloak/keycloak-realm-sample-json-dev]

Terraform used the selected providers to generate the following execution plan. Resource actions are indicated with the following symbols:
  + create

Terraform will perform the following actions:

  # module.postgresql_deployer[0].kubernetes_service.keycloak_postgresql-service will be created
  + resource "kubernetes_service" "keycloak_postgresql-service" {
      + id                     = (known after apply)
      + status                 = (known after apply)
      + wait_for_load_balancer = true

      + metadata {
          + annotations      = {
              + "networking.gke.io/load-balancer-type" = "Internal"
            }
          + generation       = (known after apply)
          + name             = "postgresql"
          + namespace        = "keycloak"
          + resource_version = (known after apply)
          + uid              = (known after apply)
        }

      + spec {
          + allocate_load_balancer_node_ports = true
          + cluster_ip                        = (known after apply)
          + cluster_ips                       = (known after apply)
          + external_traffic_policy           = (known after apply)
          + health_check_node_port            = (known after apply)
          + internal_traffic_policy           = (known after apply)
          + ip_families                       = (known after apply)
          + ip_family_policy                  = (known after apply)
          + publish_not_ready_addresses       = false
          + selector                          = {
              + "app"  = "postgresql"
              + "role" = "postgresql-backend"
            }
          + session_affinity                  = "None"
          + type                              = "ClusterIP"

          + port {
              + node_port   = (known after apply)
              + port        = 5432
              + protocol    = "TCP"
              + target_port = "5432"
            }

          + session_affinity_config {
              + client_ip {
                  + timeout_seconds = (known after apply)
                }
            }
        }
    }

  # module.postgresql_deployer[0].kubernetes_stateful_set_v1.keycloak-postgresql-deployment will be created
  + resource "kubernetes_stateful_set_v1" "keycloak-postgresql-deployment" {
      + id               = (known after apply)
      + wait_for_rollout = true

      + metadata {
          + generation       = (known after apply)
          + labels           = {
              + "app"  = "postgresql"
              + "role" = "postgresql-backend"
            }
          + name             = "postgresql"
          + namespace        = "keycloak"
          + resource_version = (known after apply)
          + uid              = (known after apply)
        }

      + spec {
          + pod_management_policy  = (known after apply)
          + replicas               = "1"
          + revision_history_limit = (known after apply)
          + service_name           = "postgresql"

          + persistent_volume_claim_retention_policy {
              + when_deleted = (known after apply)
              + when_scaled  = (known after apply)
            }

          + selector {
              + match_labels = {
                  + "app"  = "postgresql"
                  + "role" = "postgresql-backend"
                }
            }

          + template {
              + metadata {
                  + generation       = (known after apply)
                  + labels           = {
                      + "app"  = "postgresql"
                      + "role" = "postgresql-backend"
                    }
                  + name             = (known after apply)
                  + resource_version = (known after apply)
                  + uid              = (known after apply)
                }

              + spec {
                  + automount_service_account_token  = true
                  + dns_policy                       = "ClusterFirst"
                  + enable_service_links             = true
                  + host_ipc                         = false
                  + host_network                     = false
                  + host_pid                         = false
                  + hostname                         = (known after apply)
                  + node_name                        = (known after apply)
                  + restart_policy                   = "Always"
                  + scheduler_name                   = (known after apply)
                  + service_account_name             = (known after apply)
                  + share_process_namespace          = false
                  + termination_grace_period_seconds = 60

                  + affinity {
                      + node_affinity {

                          + required_during_scheduling_ignored_during_execution {
                              + node_selector_term {
                                  + match_expressions {
                                      + key      = "topology.kubernetes.io/zone"
                                      + operator = "NotIn"
                                      + values   = [
                                          + "us-central1-f",
                                        ]
                                    }
                                }
                            }
                        }
                    }

                  + container {
                      + image                      = "centos/postgresql-95-centos7:latest"
                      + image_pull_policy          = "IfNotPresent"
                      + name                       = "keycloak-postgresql"
                      + stdin                      = false
                      + stdin_once                 = false
                      + termination_message_path   = "/dev/termination-log"
                      + termination_message_policy = (known after apply)
                      + tty                        = false

                      + env {
                          + name  = "POSTGRESQL_DATABASE"
                          + value = (sensitive)
                        }
                      + env {
                          + name  = "POSTGRESQL_USER"
                          + value = (sensitive)
                        }
                      + env {
                          + name  = "POSTGRESQL_PASSWORD"
                          + value = (sensitive)
                        }
                      + env {
                          + name  = "POSTGRESQL_MAX_CONNECTIONS"
                          + value = "100"
                        }
                      + env {
                          + name  = "POSTGRESQL_SHARED_BUFFERS"
                          + value = "12MB"
                        }

                      + liveness_probe {
                          + failure_threshold     = 3
                          + initial_delay_seconds = 30
                          + period_seconds        = 10
                          + success_threshold     = 1
                          + timeout_seconds       = 1

                          + tcp_socket {
                              + port = "5432"
                            }
                        }

                      + port {
                          + container_port = 5432
                          + protocol       = "TCP"
                        }

                      + readiness_probe {
                          + failure_threshold     = 3
                          + initial_delay_seconds = 5
                          + period_seconds        = 10
                          + success_threshold     = 1
                          + timeout_seconds       = 1

                          + exec {
                              + command = [
                                  + "/bin/sh",
                                  + "-i",
                                  + "-c",
                                  + "psql 127.0.0.1 -U keycloak -q -d keycloak -c SELECT 1",
                                ]
                            }
                        }

                      + resources {
                          + limits   = (known after apply)
                          + requests = (known after apply)
                        }

                      + volume_mount {
                          + mount_path        = "/var/lib/pgsql/data"
                          + mount_propagation = "None"
                          + name              = "keycloak-postgresql-data"
                          + read_only         = false
                        }
                    }

                  + image_pull_secrets {
                      + name = (known after apply)
                    }

                  + readiness_gate {
                      + condition_type = (known after apply)
                    }

                  + security_context {
                      + fs_group     = "26"
                      + run_as_group = "26"
                      + run_as_user  = "26"
                    }

                  + volume {
                      + name = "keycloak-postgresql-data"

                      + persistent_volume_claim {
                          + claim_name = "keycloak-postgresql-rw-once-persistent-volume-claim"
                          + read_only  = false
                        }
                    }
                }
            }
        }
    }

Plan: 2 to add, 0 to change, 0 to destroy.
```
### [Postgresql Deployed](#postgresql-deployed)
```shell
ssensoft002@ssensoft002-mac keycloak % terraform apply -var="google_service_account=cicd-404@ssensoft-dev.iam.gserviceaccount.com" -var="project_id=ssensoft-dev" 
data.google_service_account_access_token.default_sa_access_token: Reading...
data.google_service_account_access_token.default_sa_access_token: Read complete after 1s [id=projects/-/serviceAccounts/cicd-404@ssensoft-dev.iam.gserviceaccount.com]
module.secret_manager_microcks_json_creator[0].data.google_secret_manager_secret_version.microcks_realm_sample: Reading...
module.secret_manager_postgresql_setup[0].data.google_secret_manager_secret_version.postgresql_password_secret_name: Reading...
module.secret_manager_microcks_json_creator[0].data.google_secret_manager_secret_version.keycloak_admin_username_secret_name: Reading...
module.secret_manager_microcks_json_creator[0].data.google_secret_manager_secret_version.keycloak_admin_password_secret_name: Reading...
module.secret_manager_postgresql_setup[0].data.google_secret_manager_secret_version.postgresql_database_secret_name: Reading...
module.secret_manager_postgresql_setup[0].data.google_secret_manager_secret_version.postgresql_username_secret_name: Reading...
module.secret_manager_microcks_json_creator[0].data.google_secret_manager_secret_version.keycloak_admin_username_secret_name: Read complete after 0s [id=projects/819780835284/secrets/uraccess-keycloak-admin-username/versions/1]
module.secret_manager_microcks_json_creator[0].data.google_secret_manager_secret_version.keycloak_admin_password_secret_name: Read complete after 0s [id=projects/819780835284/secrets/uraccess-keycloak-admin-password/versions/1]
module.secret_manager_postgresql_setup[0].data.google_secret_manager_secret_version.postgresql_database_secret_name: Read complete after 1s [id=projects/819780835284/secrets/uraccess-postgresql-database/versions/1]
module.secret_manager_postgresql_setup[0].data.google_secret_manager_secret_version.postgresql_password_secret_name: Read complete after 1s [id=projects/819780835284/secrets/uraccess-postgresql-password/versions/2]
module.secret_manager_microcks_json_creator[0].data.google_secret_manager_secret_version.microcks_realm_sample: Read complete after 1s [id=projects/819780835284/secrets/keycloak-realm-sample-json-dev/versions/1]
module.secret_manager_microcks_file_creator_secret[0].kubernetes_secret.json_files: Refreshing state... [id=keycloak/keycloak-realm-sample-json-dev]
module.secret_manager_postgresql_setup[0].data.google_secret_manager_secret_version.postgresql_username_secret_name: Read complete after 1s [id=projects/819780835284/secrets/uraccess-postgresql-username/versions/1]

Terraform used the selected providers to generate the following execution plan. Resource actions are indicated with the following symbols:
  + create

Terraform will perform the following actions:

  # module.postgresql_deployer[0].kubernetes_service.keycloak_postgresql-service will be created
  + resource "kubernetes_service" "keycloak_postgresql-service" {
      + id                     = (known after apply)
      + status                 = (known after apply)
      + wait_for_load_balancer = true

      + metadata {
          + annotations      = {
              + "networking.gke.io/load-balancer-type" = "Internal"
            }
          + generation       = (known after apply)
          + name             = "postgresql"
          + namespace        = "keycloak"
          + resource_version = (known after apply)
          + uid              = (known after apply)
        }

      + spec {
          + allocate_load_balancer_node_ports = true
          + cluster_ip                        = (known after apply)
          + cluster_ips                       = (known after apply)
          + external_traffic_policy           = (known after apply)
          + health_check_node_port            = (known after apply)
          + internal_traffic_policy           = (known after apply)
          + ip_families                       = (known after apply)
          + ip_family_policy                  = (known after apply)
          + publish_not_ready_addresses       = false
          + selector                          = {
              + "app"  = "postgresql"
              + "role" = "postgresql-backend"
            }
          + session_affinity                  = "None"
          + type                              = "ClusterIP"

          + port {
              + node_port   = (known after apply)
              + port        = 5432
              + protocol    = "TCP"
              + target_port = "5432"
            }

          + session_affinity_config {
              + client_ip {
                  + timeout_seconds = (known after apply)
                }
            }
        }
    }

  # module.postgresql_deployer[0].kubernetes_stateful_set_v1.keycloak-postgresql-deployment will be created
  + resource "kubernetes_stateful_set_v1" "keycloak-postgresql-deployment" {
      + id               = (known after apply)
      + wait_for_rollout = true

      + metadata {
          + generation       = (known after apply)
          + labels           = {
              + "app"  = "postgresql"
              + "role" = "postgresql-backend"
            }
          + name             = "postgresql"
          + namespace        = "keycloak"
          + resource_version = (known after apply)
          + uid              = (known after apply)
        }

      + spec {
          + pod_management_policy  = (known after apply)
          + replicas               = "1"
          + revision_history_limit = (known after apply)
          + service_name           = "postgresql"

          + persistent_volume_claim_retention_policy {
              + when_deleted = (known after apply)
              + when_scaled  = (known after apply)
            }

          + selector {
              + match_labels = {
                  + "app"  = "postgresql"
                  + "role" = "postgresql-backend"
                }
            }

          + template {
              + metadata {
                  + generation       = (known after apply)
                  + labels           = {
                      + "app"  = "postgresql"
                      + "role" = "postgresql-backend"
                    }
                  + name             = (known after apply)
                  + resource_version = (known after apply)
                  + uid              = (known after apply)
                }

              + spec {
                  + automount_service_account_token  = true
                  + dns_policy                       = "ClusterFirst"
                  + enable_service_links             = true
                  + host_ipc                         = false
                  + host_network                     = false
                  + host_pid                         = false
                  + hostname                         = (known after apply)
                  + node_name                        = (known after apply)
                  + restart_policy                   = "Always"
                  + scheduler_name                   = (known after apply)
                  + service_account_name             = (known after apply)
                  + share_process_namespace          = false
                  + termination_grace_period_seconds = 60

                  + affinity {
                      + node_affinity {

                          + required_during_scheduling_ignored_during_execution {
                              + node_selector_term {
                                  + match_expressions {
                                      + key      = "topology.kubernetes.io/zone"
                                      + operator = "NotIn"
                                      + values   = [
                                          + "us-central1-f",
                                        ]
                                    }
                                }
                            }
                        }
                    }

                  + container {
                      + image                      = "centos/postgresql-95-centos7:latest"
                      + image_pull_policy          = "IfNotPresent"
                      + name                       = "keycloak-postgresql"
                      + stdin                      = false
                      + stdin_once                 = false
                      + termination_message_path   = "/dev/termination-log"
                      + termination_message_policy = (known after apply)
                      + tty                        = false

                      + env {
                          + name  = "POSTGRESQL_DATABASE"
                          + value = (sensitive)
                        }
                      + env {
                          + name  = "POSTGRESQL_USER"
                          + value = (sensitive)
                        }
                      + env {
                          + name  = "POSTGRESQL_PASSWORD"
                          + value = (sensitive)
                        }
                      + env {
                          + name  = "POSTGRESQL_MAX_CONNECTIONS"
                          + value = "100"
                        }
                      + env {
                          + name  = "POSTGRESQL_SHARED_BUFFERS"
                          + value = "12MB"
                        }

                      + liveness_probe {
                          + failure_threshold     = 3
                          + initial_delay_seconds = 30
                          + period_seconds        = 10
                          + success_threshold     = 1
                          + timeout_seconds       = 1

                          + tcp_socket {
                              + port = "5432"
                            }
                        }

                      + port {
                          + container_port = 5432
                          + protocol       = "TCP"
                        }

                      + readiness_probe {
                          + failure_threshold     = 3
                          + initial_delay_seconds = 5
                          + period_seconds        = 10
                          + success_threshold     = 1
                          + timeout_seconds       = 1

                          + exec {
                              + command = [
                                  + "/bin/sh",
                                  + "-i",
                                  + "-c",
                                  + "psql 127.0.0.1 -U keycloak -q -d keycloak -c SELECT 1",
                                ]
                            }
                        }

                      + resources {
                          + limits   = (known after apply)
                          + requests = (known after apply)
                        }

                      + volume_mount {
                          + mount_path        = "/var/lib/pgsql/data"
                          + mount_propagation = "None"
                          + name              = "keycloak-postgresql-data"
                          + read_only         = false
                        }
                    }

                  + image_pull_secrets {
                      + name = (known after apply)
                    }

                  + readiness_gate {
                      + condition_type = (known after apply)
                    }

                  + security_context {
                      + fs_group     = "26"
                      + run_as_group = "26"
                      + run_as_user  = "26"
                    }

                  + volume {
                      + name = "keycloak-postgresql-data"

                      + persistent_volume_claim {
                          + claim_name = "keycloak-postgresql-rw-once-persistent-volume-claim"
                          + read_only  = false
                        }
                    }
                }
            }
        }
    }

Plan: 2 to add, 0 to change, 0 to destroy.

Do you want to perform these actions?
  Terraform will perform the actions described above.
  Only 'yes' will be accepted to approve.

  Enter a value: yes

module.postgresql_deployer[0].kubernetes_service.keycloak_postgresql-service: Creating...
module.postgresql_deployer[0].kubernetes_stateful_set_v1.keycloak-postgresql-deployment: Creating...
module.postgresql_deployer[0].kubernetes_service.keycloak_postgresql-service: Creation complete after 0s [id=keycloak/postgresql]
module.postgresql_deployer[0].kubernetes_stateful_set_v1.keycloak-postgresql-deployment: Still creating... [10s elapsed]
module.postgresql_deployer[0].kubernetes_stateful_set_v1.keycloak-postgresql-deployment: Still creating... [20s elapsed]
module.postgresql_deployer[0].kubernetes_stateful_set_v1.keycloak-postgresql-deployment: Still creating... [30s elapsed]
module.postgresql_deployer[0].kubernetes_stateful_set_v1.keycloak-postgresql-deployment: Creation complete after 36s [id=keycloak/postgresql]

Apply complete! Resources: 2 added, 0 changed, 0 destroyed.

Outputs:

keycloak_deployed = []
kubernetes_microcks_realm_sample_secret_creator_secret_name = <sensitive>
postgresql_deployed = []
secret_manager_microcks_json_data_creator = <sensitive>
secret_manager_progresql_setup = <sensitive>
```
### [Deploy Only Keycloak](#deploy-only-keycloak)
This is just a Keycloak decoupled deployment

```shell
ssensoft002@ssensoft002-mac keycloak % terraform apply -var="google_service_account=cicd-404@ssensoft-dev.iam.gserviceaccount.com" -var="project_id=ssensoft-dev" 
data.google_service_account_access_token.default_sa_access_token: Reading...
data.google_service_account_access_token.default_sa_access_token: Read complete after 0s [id=projects/-/serviceAccounts/cicd-404@ssensoft-dev.iam.gserviceaccount.com]
module.secret_manager_postgresql_setup[0].data.google_secret_manager_secret_version.postgresql_database_secret_name: Reading...
module.secret_manager_postgresql_setup[0].data.google_secret_manager_secret_version.postgresql_password_secret_name: Reading...
module.secret_manager_microcks_json_creator[0].data.google_secret_manager_secret_version.keycloak_admin_username_secret_name: Reading...
module.secret_manager_microcks_json_creator[0].data.google_secret_manager_secret_version.keycloak_admin_password_secret_name: Reading...
module.secret_manager_postgresql_setup[0].data.google_secret_manager_secret_version.postgresql_username_secret_name: Reading...
module.secret_manager_microcks_json_creator[0].data.google_secret_manager_secret_version.microcks_realm_sample: Reading...
module.postgresql_deployer[0].kubernetes_service.keycloak_postgresql-service: Refreshing state... [id=keycloak/postgresql]
module.secret_manager_postgresql_setup[0].data.google_secret_manager_secret_version.postgresql_username_secret_name: Read complete after 0s [id=projects/819780835284/secrets/uraccess-postgresql-username/versions/1]
module.secret_manager_microcks_json_creator[0].data.google_secret_manager_secret_version.keycloak_admin_password_secret_name: Read complete after 0s [id=projects/819780835284/secrets/uraccess-keycloak-admin-password/versions/1]
module.secret_manager_postgresql_setup[0].data.google_secret_manager_secret_version.postgresql_password_secret_name: Read complete after 0s [id=projects/819780835284/secrets/uraccess-postgresql-password/versions/2]
module.secret_manager_microcks_json_creator[0].data.google_secret_manager_secret_version.keycloak_admin_username_secret_name: Read complete after 0s [id=projects/819780835284/secrets/uraccess-keycloak-admin-username/versions/1]
module.secret_manager_postgresql_setup[0].data.google_secret_manager_secret_version.postgresql_database_secret_name: Read complete after 0s [id=projects/819780835284/secrets/uraccess-postgresql-database/versions/1]
module.postgresql_deployer[0].kubernetes_stateful_set_v1.keycloak-postgresql-deployment: Refreshing state... [id=keycloak/postgresql]
module.secret_manager_microcks_json_creator[0].data.google_secret_manager_secret_version.microcks_realm_sample: Read complete after 0s [id=projects/819780835284/secrets/keycloak-realm-sample-json-dev/versions/1]
module.secret_manager_microcks_file_creator_secret[0].kubernetes_secret.json_files: Refreshing state... [id=keycloak/keycloak-realm-sample-json-dev]

Terraform used the selected providers to generate the following execution plan. Resource actions are indicated with the following symbols:
  + create

Terraform will perform the following actions:

  # module.keycloak_deployer[0].kubernetes_service.keycloak-service will be created
  + resource "kubernetes_service" "keycloak-service" {
      + id                     = (known after apply)
      + status                 = (known after apply)
      + wait_for_load_balancer = true

      + metadata {
          + annotations      = {
              + "networking.gke.io/load-balancer-type" = "Internal"
            }
          + generation       = (known after apply)
          + name             = "keycloak"
          + namespace        = "keycloak"
          + resource_version = (known after apply)
          + uid              = (known after apply)
        }

      + spec {
          + allocate_load_balancer_node_ports = true
          + cluster_ip                        = (known after apply)
          + cluster_ips                       = (known after apply)
          + external_traffic_policy           = (known after apply)
          + health_check_node_port            = (known after apply)
          + internal_traffic_policy           = (known after apply)
          + ip_families                       = (known after apply)
          + ip_family_policy                  = (known after apply)
          + publish_not_ready_addresses       = false
          + selector                          = {
              + "app"  = "keycloak"
              + "role" = "keycloak-backend"
            }
          + session_affinity                  = "None"
          + type                              = "ClusterIP"

          + port {
              + node_port   = (known after apply)
              + port        = 18080
              + protocol    = "TCP"
              + target_port = "8080"
            }

          + session_affinity_config {
              + client_ip {
                  + timeout_seconds = (known after apply)
                }
            }
        }
    }

  # module.keycloak_deployer[0].kubernetes_stateful_set_v1.keycloak-sso-deployment will be created
  + resource "kubernetes_stateful_set_v1" "keycloak-sso-deployment" {
      + id               = (known after apply)
      + wait_for_rollout = true

      + metadata {
          + generation       = (known after apply)
          + labels           = {
              + "app"  = "keycloak"
              + "role" = "keycloak-backend"
            }
          + name             = "keycloak"
          + namespace        = "keycloak"
          + resource_version = (known after apply)
          + uid              = (known after apply)
        }

      + spec {
          + pod_management_policy  = (known after apply)
          + replicas               = "1"
          + revision_history_limit = (known after apply)
          + service_name           = "keycloak"

          + persistent_volume_claim_retention_policy {
              + when_deleted = (known after apply)
              + when_scaled  = (known after apply)
            }

          + selector {
              + match_labels = {
                  + "app"  = "keycloak"
                  + "role" = "keycloak-backend"
                }
            }

          + template {
              + metadata {
                  + generation       = (known after apply)
                  + labels           = {
                      + "app"  = "keycloak"
                      + "role" = "keycloak-backend"
                    }
                  + name             = (known after apply)
                  + resource_version = (known after apply)
                  + uid              = (known after apply)
                }

              + spec {
                  + automount_service_account_token  = true
                  + dns_policy                       = "ClusterFirst"
                  + enable_service_links             = true
                  + host_ipc                         = false
                  + host_network                     = false
                  + host_pid                         = false
                  + hostname                         = (known after apply)
                  + node_name                        = (known after apply)
                  + restart_policy                   = "Always"
                  + scheduler_name                   = (known after apply)
                  + service_account_name             = (known after apply)
                  + share_process_namespace          = false
                  + termination_grace_period_seconds = 900

                  + affinity {
                      + node_affinity {

                          + required_during_scheduling_ignored_during_execution {
                              + node_selector_term {
                                  + match_expressions {
                                      + key      = "topology.kubernetes.io/zone"
                                      + operator = "NotIn"
                                      + values   = [
                                          + "us-central1-f",
                                        ]
                                    }
                                }
                            }
                        }
                    }

                  + container {
                      + args                       = [
                          + "start-dev --import-realm",
                        ]
                      + image                      = "quay.io/keycloak/keycloak:21.1.1"
                      + image_pull_policy          = "Always"
                      + name                       = "keycloak-sso"
                      + stdin                      = false
                      + stdin_once                 = false
                      + termination_message_path   = "/dev/termination-log"
                      + termination_message_policy = (known after apply)
                      + tty                        = false

                      + env {
                          + name  = "KEYCLOAK_ADMIN"
                          + value = (sensitive)
                        }
                      + env {
                          + name  = "KEYCLOAK_ADMIN_PASSWORD"
                          + value = (sensitive)
                        }
                      + env {
                          + name  = "KEYCLOAK_IMPORT"
                          + value = "/opt/keycloak/data/import/microcks-realm-sample.json"
                        }
                      + env {
                          + name  = "KC_HOSTNAME_ADMIN_URL"
                          + value = "https://keycloak.uraccess.com"
                        }
                      + env {
                          + name  = "KC_HOSTNAME_URL"
                          + value = "https://keycloak.uraccess.com"
                        }
                      + env {
                          + name = "INTERNAL_POD_IP"

                          + value_from {

                              + field_ref {
                                  + api_version = "v1"
                                  + field_path  = "status.podIP"
                                }
                            }
                        }
                      + env {
                          + name  = "OPERATING_MODE"
                          + value = "clustered"
                        }
                      + env {
                          + name  = "KC_DB"
                          + value = "postgres"
                        }
                      + env {
                          + name  = "KC_DB_USER"
                          + value = (sensitive)
                        }
                      + env {
                          + name  = "KC_DB_PASSWORD"
                          + value = (sensitive)
                        }
                      + env {
                          + name  = "KC_DB_URL_DATABASE"
                          + value = (sensitive)
                        }
                      + env {
                          + name  = "KC_DB_URL_HOST"
                          + value = "10.2.14.49"
                        }
                      + env {
                          + name  = "KC_PROXY"
                          + value = "edge"
                        }

                      + port {
                          + container_port = 8080
                          + protocol       = "TCP"
                        }
                      + port {
                          + container_port = 8778
                          + protocol       = "TCP"
                        }

                      + resources {
                          + limits   = (known after apply)
                          + requests = (known after apply)
                        }

                      + security_context {
                          + allow_privilege_escalation = true
                          + privileged                 = false
                          + read_only_root_filesystem  = false
                        }

                      + volume_mount {
                          + mount_path        = "/opt/keycloak/data/import"
                          + mount_propagation = "None"
                          + name              = "keycloak-volume"
                          + read_only         = false
                        }
                    }

                  + image_pull_secrets {
                      + name = (known after apply)
                    }

                  + readiness_gate {
                      + condition_type = (known after apply)
                    }

                  + volume {
                      + name = "keycloak-volume"

                      + secret {
                          + default_mode = "0644"
                          + secret_name  = "keycloak-realm-sample-json-dev"

                          + items {
                              + key  = "microcks-realm-sample.json"
                              + path = "microcks-realm-sample.json"
                            }
                        }
                    }
                }
            }
        }
    }

Plan: 2 to add, 0 to change, 0 to destroy.

Do you want to perform these actions?
  Terraform will perform the actions described above.
  Only 'yes' will be accepted to approve.

  Enter a value: yes

module.keycloak_deployer[0].kubernetes_service.keycloak-service: Creating...
module.keycloak_deployer[0].kubernetes_stateful_set_v1.keycloak-sso-deployment: Creating...
module.keycloak_deployer[0].kubernetes_service.keycloak-service: Creation complete after 0s [id=keycloak/keycloak]
module.keycloak_deployer[0].kubernetes_stateful_set_v1.keycloak-sso-deployment: Still creating... [10s elapsed]
module.keycloak_deployer[0].kubernetes_stateful_set_v1.keycloak-sso-deployment: Creation complete after 16s [id=keycloak/keycloak]

Apply complete! Resources: 2 added, 0 changed, 0 destroyed.

Outputs:

keycloak_deployed = []
kubernetes_microcks_realm_sample_secret_creator_secret_name = <sensitive>
postgresql_deployed = []
secret_manager_microcks_json_data_creator = <sensitive>
secret_manager_progresql_setup = <sensitive>
```
### [Troubleshooting Startup of Keycloak with Postgresql](#trouble-shoot-startup-keycloak-postgresql)
```shell
kubectl logs keycloak-0 -c keycloak-sso -n keycloak
```
output:
```shell
Updating the configuration and installing your custom providers, if any. Please wait.
2024-04-27 17:54:16,959 INFO  [io.quarkus.deployment.QuarkusAugmentor] (main) Quarkus augmentation completed in 26962ms
2024-04-27 17:54:23,167 INFO  [org.keycloak.quarkus.runtime.hostname.DefaultHostnameProvider] (main) Hostname settings: Base URL: https://keycloak.uraccess.com, Hostname: keycloak.uraccess.com, Strict HTTPS: true, Path: /, Strict BackChannel: false, Admin URL: https://keycloak.uraccess.com, Admin: keycloak.uraccess.com, Port: -1, Proxied: true
2024-04-27 17:54:27,470 WARN  [io.quarkus.agroal.runtime.DataSources] (main) Datasource <default> enables XA but transaction recovery is not enabled. Please enable transaction recovery by setting quarkus.transaction-manager.enable-recovery=true, otherwise data may be lost if the application is terminated abruptly
2024-04-27 17:54:28,277 WARN  [io.agroal.pool] (agroal-11) Datasource '<default>': Connection to 10.2.3.90:5432 refused. Check that the hostname and port are correct and that the postmaster is accepting TCP/IP connections.
2024-04-27 17:54:28,279 WARN  [org.hibernate.engine.jdbc.env.internal.JdbcEnvironmentInitiator] (JPA Startup Thread: keycloak-default) HHH000342: Could not obtain connection to query metadata: org.postgresql.util.PSQLException: Connection to 10.2.3.90:5432 refused. Check that the hostname and port are correct and that the postmaster is accepting TCP/IP connections.
	at org.postgresql.core.v3.ConnectionFactoryImpl.openConnectionImpl(ConnectionFactoryImpl.java:319)
	at org.postgresql.core.ConnectionFactory.openConnection(ConnectionFactory.java:49)
	at org.postgresql.jdbc.PgConnection.<init>(PgConnection.java:247)
	at org.postgresql.Driver.makeConnection(Driver.java:434)
	at org.postgresql.Driver.connect(Driver.java:291)
	at java.sql/java.sql.DriverManager.getConnection(DriverManager.java:681)
	at java.sql/java.sql.DriverManager.getConnection(DriverManager.java:229)
	at org.postgresql.ds.common.BaseDataSource.getConnection(BaseDataSource.java:103)
	at org.postgresql.xa.PGXADataSource.getXAConnection(PGXADataSource.java:49)
	at org.postgresql.xa.PGXADataSource.getXAConnection(PGXADataSource.java:35)
	at io.agroal.pool.ConnectionFactory.createConnection(ConnectionFactory.java:232)
	at io.agroal.pool.ConnectionPool$CreateConnectionTask.call(ConnectionPool.java:536)
	at io.agroal.pool.ConnectionPool$CreateConnectionTask.call(ConnectionPool.java:517)
	at java.base/java.util.concurrent.FutureTask.run(FutureTask.java:264)
	at io.agroal.pool.util.PriorityScheduledExecutor.beforeExecute(PriorityScheduledExecutor.java:75)
	at java.base/java.util.concurrent.ThreadPoolExecutor.runWorker(ThreadPoolExecutor.java:1134)
	at java.base/java.util.concurrent.ThreadPoolExecutor$Worker.run(ThreadPoolExecutor.java:635)
	at java.base/java.lang.Thread.run(Thread.java:833)
Caused by: java.net.ConnectException: Connection refused
	at java.base/sun.nio.ch.Net.pollConnect(Native Method)
	at java.base/sun.nio.ch.Net.pollConnectNow(Net.java:672)
	at java.base/sun.nio.ch.NioSocketImpl.timedFinishConnect(NioSocketImpl.java:542)
	at java.base/sun.nio.ch.NioSocketImpl.connect(NioSocketImpl.java:597)
	at java.base/java.net.SocksSocketImpl.connect(SocksSocketImpl.java:327)
	at java.base/java.net.Socket.connect(Socket.java:633)
	at org.postgresql.core.PGStream.createSocket(PGStream.java:241)
	at org.postgresql.core.PGStream.<init>(PGStream.java:98)
	at org.postgresql.core.v3.ConnectionFactoryImpl.tryConnect(ConnectionFactoryImpl.java:109)
	at org.postgresql.core.v3.ConnectionFactoryImpl.openConnectionImpl(ConnectionFactoryImpl.java:235)
	... 17 more

2024-04-27 17:54:29,784 INFO  [org.infinispan.SERVER] (keycloak-cache-init) ISPN005054: Native IOUring transport not available, using NIO instead: io.netty.incubator.channel.uring.IOUring
2024-04-27 17:54:29,863 WARN  [org.infinispan.PERSISTENCE] (keycloak-cache-init) ISPN000554: jboss-marshalling is deprecated and planned for removal
2024-04-27 17:54:30,109 WARN  [io.quarkus.vertx.http.runtime.VertxHttpRecorder] (main) The X-Forwarded-* and Forwarded headers will be considered when determining the proxy address. This configuration can cause a security issue as clients can forge requests and send a forwarded header that is not overwritten by the proxy. Please consider use one of these headers just to forward the proxy address in requests.
2024-04-27 17:54:30,160 INFO  [org.keycloak.broker.provider.AbstractIdentityProviderMapper] (main) Registering class org.keycloak.broker.provider.mappersync.ConfigSyncEventListener
2024-04-27 17:54:30,222 WARN  [org.infinispan.CONFIG] (keycloak-cache-init) ISPN000569: Unable to persist Infinispan internal caches as no global state enabled
2024-04-27 17:54:30,281 INFO  [org.infinispan.CONTAINER] (keycloak-cache-init) ISPN000556: Starting user marshaller 'org.infinispan.jboss.marshalling.core.JBossUserMarshaller'
2024-04-27 17:54:32,264 INFO  [org.keycloak.connections.infinispan.DefaultInfinispanConnectionProviderFactory] (main) Node name: node_673896, Site name: null
2024-04-27 17:54:32,297 WARN  [io.agroal.pool] (agroal-11) Datasource '<default>': Connection to 10.2.3.90:5432 refused. Check that the hostname and port are correct and that the postmaster is accepting TCP/IP connections.
2024-04-27 17:54:32,549 ERROR [org.keycloak.quarkus.runtime.cli.ExecutionExceptionHandler] (main) ERROR: Failed to start server in (development) mode
2024-04-27 17:54:32,550 ERROR [org.keycloak.quarkus.runtime.cli.ExecutionExceptionHandler] (main) ERROR: Failed to obtain JDBC connection
2024-04-27 17:54:32,552 ERROR [org.keycloak.quarkus.runtime.cli.ExecutionExceptionHandler] (main) ERROR: Connection to 10.2.3.90:5432 refused. Check that the hostname and port are correct and that the postmaster is accepting TCP/IP connections.
2024-04-27 17:54:32,552 ERROR [org.keycloak.quarkus.runtime.cli.ExecutionExceptionHandler] (main) ERROR: Connection refused
2024-04-27 17:54:32,553 ERROR [org.keycloak.quarkus.runtime.cli.ExecutionExceptionHandler] (main) For more details run the same command passing the '--verbose' option. Also you can use '--help' to see the details about the usage of the particular command
```
### [Postgresql Startup](#postgresql-startup)
```shell
keycloak % kubectl get svc -n keycloak
```
output:
```shell
NAME         TYPE        CLUSTER-IP   EXTERNAL-IP   PORT(S)     AGE
keycloak     ClusterIP   10.2.9.22    <none>        18080/TCP   21h
postgresql   ClusterIP   10.2.3.90    <none>        5432/TCP    21h
```
Check Postgresql:
```shell
kubectl logs postgresql-0 -c keycloak-postgresql -n keycloak  
```
output:
```shell
keycloak % kubectl describe pod postgresql-0 -n keycloak
```
output:
```shell
Warning: Can't detect memory limit from cgroups
Warning: Can't detect number of CPU cores from cgroups
waiting for server to start........LOG:  redirecting log output to logging collector process
HINT:  Future log output will appear in directory "pg_log".
... done
server started
/var/run/postgresql:5432 - accepting connections
=> sourcing /usr/share/container-scripts/postgresql/start/set_passwords.sh ...
ALTER ROLE
waiting for server to shut down....... done
server stopped
Starting server...
LOG:  redirecting log output to logging collector process
HINT:  Future log output will appear in directory "pg_log".
```

```shell
 Warning  Unhealthy  45m (x21 over 48m)  kubelet  Readiness probe errored: rpc error: code = Unavailable desc = connection error: desc = "transport: Error while dialing: dial unix /run/containerd/containerd.sock: connect: no such file or directory"
  Warning  Unhealthy  44m (x7 over 49m)   kubelet  Liveness probe failed: dial tcp 10.1.0.9:5432: i/o timeout
  Normal   Started    39m (x3 over 89m)   kubelet  Started container keycloak-postgresql
  Warning  Unhealthy  29m (x9 over 38m)   kubelet  (combined from similar events): Readiness probe failed: sh: cannot set terminal process group (-1): Inappropriate ioctl for device
sh: no job control in this shell
  Normal   Pulled     24m (x9 over 89m)     kubelet  Container image "centos/postgresql-95-centos7:latest" already present on machine
  Warning  BackOff    9m30s (x54 over 37m)  kubelet  Back-off restarting failed container keycloak-postgresql in pod postgresql-0_keycloak(1cb364ce-9d4c-4161-b169-cf24cee8e000)
  Warning  Unhealthy  23s (x74 over 42m)    kubelet  Readiness probe errored: command "/bin/sh -i -c psql 127.0.0.1 -U keycloak -q -d keycloak -c SELECT 1" timed out
keycloak % kubectl get svc -n keycloak

```
### [Terminating Pod](#terminating-pods)
Whenever you bring down deployments in terraform, check kubernetes to make sure everything is terminated before you stand up the system again otherwise it will have conflicts especially when there ports being used, etc. Use command below:
```shell
kubectl get pods -n keycloak  
```
output
```shell
NAME           READY   STATUS        RESTARTS        AGE
keycloak-0     1/1     Terminating   0               20m
postgresql-0   0/1     Terminating   3 (8m48s ago)   34m
```
```shell
kubectl delete pod keycloak-0 --grace-period=0 --force -n keycloak
Warning: Immediate deletion does not wait for confirmation that the running resource has been terminated. The resource may continue to run on the cluster indefinitely.
pod "keycloak-0" force deleted
kubectl delete pod postgresql-0 --grace-period=0 --force -n keycloak 
Warning: Immediate deletion does not wait for confirmation that the running resource has been terminated. The resource may continue to run on the cluster indefinitely.
pod "postgresql-0" force deleted
kubectl get pods -n keycloak                                      
No resources found in keycloak namespace.

```
### [Inspecting Persistent Volumes and Claims](#inspect-persistent-volumes)
```shell
kubectl get pv
NAME                                       CAPACITY   ACCESS MODES   RECLAIM POLICY   STATUS   CLAIM                                                          STORAGECLASS   REASON   AGE
pvc-8cd1846e-d773-45c1-a0a7-112c063445e3   10Gi       RWO            Delete           Bound    keycloak/keycloak-postgresql-rw-once-persistent-volume-claim   standard                44h
kubectl get pods -n keycloak                                      
```

### [Identifying Postgresql Cluster IP to Use for Keycloak to Connect](#identify-keycloak-postgresql-cluster-ip)
```shell
kubectl get svc -n keycloak
```

output:

```shell        
NAME         TYPE        CLUSTER-IP    EXTERNAL-IP   PORT(S)     AGE
keycloak     ClusterIP   10.2.3.68     <none>        18080/TCP   15h
postgresql   ClusterIP   10.2.12.251   <none>        5432/TCP    16h
```

### [Keycloak Startup](#keycloak-startup)
```shell
kubectl logs keycloak-0 -c keycloak-sso -n keycloak
```

output:

```shell      
Updating the configuration and installing your custom providers, if any. Please wait.
2024-10-15 22:15:48,483 INFO  [io.quarkus.deployment.QuarkusAugmentor] (main) Quarkus augmentation completed in 12386ms
2024-10-15 22:15:50,346 INFO  [org.keycloak.quarkus.runtime.hostname.DefaultHostnameProvider] (main) Hostname settings: Base URL: https://keycloak.uraccess.com, Hostname: keycloak.uraccess.com, Strict HTTPS: true, Path: /, Strict BackChannel: false, Admin URL: https://keycloak.uraccess.com, Admin: keycloak.uraccess.com, Port: -1, Proxied: true
2024-10-15 22:15:52,301 WARN  [io.quarkus.agroal.runtime.DataSources] (main) Datasource <default> enables XA but transaction recovery is not enabled. Please enable transaction recovery by setting quarkus.transaction-manager.enable-recovery=true, otherwise data may be lost if the application is terminated abruptly
2024-10-15 22:15:53,278 INFO  [org.infinispan.SERVER] (keycloak-cache-init) ISPN005054: Native IOUring transport not available, using NIO instead: io.netty.incubator.channel.uring.IOUring
2024-10-15 22:15:53,459 WARN  [org.infinispan.PERSISTENCE] (keycloak-cache-init) ISPN000554: jboss-marshalling is deprecated and planned for removal
2024-10-15 22:15:53,498 WARN  [org.infinispan.CONFIG] (keycloak-cache-init) ISPN000569: Unable to persist Infinispan internal caches as no global state enabled
2024-10-15 22:15:53,543 INFO  [org.infinispan.CONTAINER] (keycloak-cache-init) ISPN000556: Starting user marshaller 'org.infinispan.jboss.marshalling.core.JBossUserMarshaller'
2024-10-15 22:15:53,802 WARN  [io.quarkus.vertx.http.runtime.VertxHttpRecorder] (main) The X-Forwarded-* and Forwarded headers will be considered when determining the proxy address. This configuration can cause a security issue as clients can forge requests and send a forwarded header that is not overwritten by the proxy. Please consider use one of these headers just to forward the proxy address in requests.
2024-10-15 22:15:54,576 INFO  [org.keycloak.connections.infinispan.DefaultInfinispanConnectionProviderFactory] (main) Node name: node_574905, Site name: null
2024-10-15 22:15:56,687 INFO  [org.keycloak.quarkus.runtime.storage.legacy.liquibase.QuarkusJpaUpdaterProvider] (main) Initializing database schema. Using changelog META-INF/jpa-changelog-master.xml
2024-10-15 22:16:00,000 INFO  [org.keycloak.broker.provider.AbstractIdentityProviderMapper] (main) Registering class org.keycloak.broker.provider.mappersync.ConfigSyncEventListener
2024-10-15 22:16:00,018 INFO  [org.keycloak.services] (main) KC-SERVICES0050: Initializing master realm
2024-10-15 22:16:02,651 INFO  [org.keycloak.exportimport.singlefile.SingleFileImportProvider] (main) Full importing from file /opt/keycloak/bin/../data/import/microcks-realm-sample.json
2024-10-15 22:16:05,758 INFO  [org.keycloak.exportimport.util.ImportUtils] (main) Realm 'microcks' imported
2024-10-15 22:16:05,842 INFO  [org.keycloak.exportimport.dir.DirImportProvider] (main) Importing from directory /opt/keycloak/bin/../data/import
2024-10-15 22:16:05,842 INFO  [org.keycloak.services] (main) KC-SERVICES0030: Full model import requested. Strategy: IGNORE_EXISTING
2024-10-15 22:16:05,848 INFO  [org.keycloak.services] (main) KC-SERVICES0032: Import finished successfully
2024-10-15 22:16:06,022 INFO  [io.quarkus] (main) Keycloak 21.1.1 on JVM (powered by Quarkus 2.13.7.Final) started in 17.353s. Listening on: http://0.0.0.0:8080
2024-10-15 22:16:06,023 INFO  [io.quarkus] (main) Profile dev activated. 
2024-10-15 22:16:06,023 INFO  [io.quarkus] (main) Installed features: [agroal, cdi, hibernate-orm, jdbc-h2, jdbc-mariadb, jdbc-mssql, jdbc-mysql, jdbc-oracle, jdbc-postgresql, keycloak, logging-gelf, micrometer, narayana-jta, reactive-routes, resteasy, resteasy-jackson, smallrye-context-propagation, smallrye-health, vertx]
2024-10-15 22:16:06,088 INFO  [org.keycloak.services] (main) KC-SERVICES0009: Added user 'admin' to realm 'master'
2024-10-15 22:16:06,092 WARN  [org.keycloak.quarkus.runtime.KeycloakMain] (main) Running the server in development mode. DO NOT use this configuration in production.
```

### [Inspect the Mounts](#inspect-mounts)
```shell
kubectl exec -it keycloak-0 -c keycloak-sso -n keycloak -- cat /opt/keycloak/data/import/microcks-realm-sample.json
{
  "id": "microcks",
  "realm": "microcks",
  "displayName": "Microcks",
  "enabled": true,
  "sslRequired": "none",
  "registrationAllowed": false,
  "users" : [
    {
      "username" : "admin",
      "enabled": true,
      "credentials" : [
        { "type" : "password",
          "value" : "xxxx-my-x" }
      ],
      "realmRoles": [],
      "applicationRoles": {
        "realm-management": [ "manage-users", "manage-clients" ],
        "account": [ "manage-account" ],
        "microcks-app": [ "user", "manager", "admin"]
        .
        .
```
### [More Information on Keycloak](#keycloak-information)
- Use this [link here](https://github.com/keycloak/keycloak) to find more information about Keycloak.

### [Troubleshooting Google Cloud Log in](#troubleshooting-google-cloud-log-in)
- Use this [link here](https://cloud.google.com/sdk/docs/authorizing) to find more information about troubleshooting Google Cloud log in issues.
- Use this [link here](https://cloud.google.com/sdk/docs/initializing) to find more information about troubleshooting Google Cloud SDK initialization issues.
- While trying to initialize a terraform state, you may run into issues with Google Cloud SDK authentication. Make sure you have the latest version of the Google Cloud SDK installed and that you are logged in to your Google Cloud account.
- If you run in to this error below:
```shell
terraform init \ 
    -backend-config="bucket=ssensoft-dev-state-tf" \
    -backend-config="prefix=deploy/keycloak-mysql"  
    ```
output: 
    
```shell

Initializing the backend...
Initializing modules...
- keycloak_deployer in modules/deploy/backend/keycloak
- secret_manager_keycloak_credentials_setup in modules/infrastructure/keycloak/data
╷
│ Error: Failed to get existing workspaces: querying Cloud Storage failed: Get "https://storage.googleapis.com/storage/v1/b/ssensoft-dev-state-tf/o?alt=json&delimiter=%2F&endOffset=&includeTrailingDelimiter=false&pageToken=&prefix=deploy%2Fkeycloak-mysql%2F&prettyPrint=false&projection=full&startOffset=&versions=false": oauth2: "invalid_grant" "Bad Request"
│ 
│ 
  
```
- To resolve this issue, run the command below to log in to your Google Cloud account and authenticate your credentials:
```shell
gcloud auth login                                 
Your browser has been opened to visit:

    https://accounts.google.com/o/oauth2/auth?response_type=code&client_id=32555940559.apps.googleusercontent.com&redirect_uri=http%3A%2F%2Flocalhost%3A8085%2F&scope=openid+https%3A%2F%2Fwww.googleapis.com%2Fauth%2Fuserinfo.email+https%3A%2F%2Fwww.googleapis.com%2Fauth%2Fcloud-platform+https%3A%2F%2Fwww.googleapis.com%2Fauth%2Fappengine.admin+https%3A%2F%2Fwww.googleapis.com%2Fauth%2Fsqlservice.login+https%3A%2F%2Fwww.googleapis.com%2Fauth%2Fcompute+https%3A%2F%2Fwww.googleapis.com%2Fauth%2Faccounts.reauth&state=8gjKP3fTzQPnCCIJd245ZP4G2fAJaA&access_type=offline&code_challenge=KOEEgJdyIoyfR_3ZkKxvDmUcb0cA0EO0f7ahCvt1Z1M&code_challenge_method=S256


You are now logged in as [francis.ssennoga@gmail.com].
Your current project is [ssensoft-dev].  You can change this setting by running:
  $ gcloud config set project PROJECT_ID


Updates are available for some Google Cloud CLI components.  To install them,
please run:
  $ gcloud components update

```
Here are some steps to troubleshoot this issue:
1. Make sure you have the latest version of the Google Cloud SDK installed.
2. Run the command `gcloud auth login` to log in to your Google Cloud account.
3. If you are still having issues, try running the command `gcloud auth application-default login` to log in with application default credentials.
4. If you are still having issues, try running the command `gcloud auth revoke` to revoke any existing credentials and then run `gcloud auth login` again.
5. If you are still having issues, try running the command `gcloud auth application-default revoke` to revoke any existing application default credentials and then run `gcloud auth application-default login` again.
6. If you are still having issues, try running the command `gcloud auth list` to see which accounts are currently authenticated and make sure the correct account is set as the active account.
7. If you are still having issues, try running the command `gcloud config list` to see the current configuration and make sure the correct project is set as the active project.
8. If you are still having issues, try running the command `gcloud config set project PROJECT_ID` to set the correct project as the active project.
9. If you are still having issues, try running the command `gcloud config set account ACCOUNT_EMAIL` to set the correct account as the active account.
10. If you are still having issues, try running the command `gcloud config unset account` to unset the active account and then run `gcloud auth login`

If you get the following error when running terraform init or reconfigure:
```shell
terraform init -reconfigure \                                                                                                 
    -backend-config="bucket=ssensoft-dev-state-tf" \
    -backend-config="prefix=deployments/keycloak-mysql"
```
output:
```shell
Initializing the backend...
Initializing modules...
╷
│ Error: Failed to get existing workspaces: querying Cloud Storage failed: Get "https://storage.googleapis.com/storage/v1/b/ssensoft-dev-state-tf/o?alt=json&delimiter=%2F&endOffset=&includeTrailingDelimiter=false&pageToken=&prefix=deployments%2Fkeycloak-mysql%2F&prettyPrint=false&projection=full&startOffset=&versions=false": oauth2: "invalid_grant" "Bad Request"
```
Resolution:
```shell
This error occurs when Terraform’s Google Cloud Storage (GCS) backend fails to authenticate because your local Google Cloud credentials have expired or been revoked.
Run the following command in your terminal to refresh your Application Default Credentials (ADC) and retry your Terraform command:
bash
gcloud auth application-default login
```
### [Upgrading Google Cloud ClI](#upgrading-google-cloud-cli)
- Use command below to upgrade your Google Cloud CLI:
```shell
gcloud components update
```

output:
```shell
Beginning update. This process may take several minutes.


Your current Google Cloud CLI version is: 586.0.0
You will be upgraded to version: 596.0.2

┌─────────────────────────────────────────────────────────────────────────────┐
│                      These components will be updated.                      │
├─────────────────────────────────────────────────────┬────────────┬──────────┤
│                         Name                        │  Version   │   Size   │
├─────────────────────────────────────────────────────┼────────────┼──────────┤
│ BigQuery Command Line Tool                          │     2.1.43 │  2.2 MiB │
│ BigQuery Command Line Tool (Platform Specific)      │     2.1.43 │  < 1 MiB │
│ Cloud Storage Command Line Tool                     │       5.39 │ 12.3 MiB │
│ Cloud Storage Command Line Tool (Platform Specific) │       5.39 │  < 1 MiB │
│ Google Cloud CLI Core Libraries                     │ 2026.12.23 │ 29.9 MiB │
│ Google Cloud CLI Core Libraries (Platform Specific) │ 2026.12.14 │  < 1 MiB │
│ Google Cloud CRC32C Hash Tool (Platform Specific)   │      1.0.2 │  1.6 MiB │
│ gcloud cli dependencies                             │ 2026.12.14 │  7.1 MiB │
│ gke-gcloud-auth-plugin (Platform Specific)          │     0.5.23 │  4.0 MiB │
└─────────────────────────────────────────────────────┴────────────┴──────────┘
.
.
Successfully built crcmod
Installing collected packages: crcmod, typing-extensions, pycparser, google_crc32c, certifi, grpcio, cffi, cryptography, pyopenssl
Successfully installed certifi-2026.11.20 cffi-2.1.1 crcmod-1.7 cryptography-48.0.1 google_crc32c-1.9.1 grpcio-1.85.4 pycparser-3.12 pyopenssl-26.2.0 typing-extensions-4.16.0
Virtual env enabled.

Performing post processing steps...done.                                                                                                                                                                                                                    

Update done!

To revert your CLI to the previously installed version, you may run:
  $ gcloud components update --version 586.0.0
```