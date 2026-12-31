resource "kubernetes_stateful_set_v1" "keycloak-mysql-sso-deployment" {
  metadata {
    name      = "keycloak-mysql"
    namespace = var.keycloak_namespace
    labels = {
      app  = var.app
      role = var.app_role
    }
  }
  spec {
    service_name = "keycloak-mysql"
    replicas     = var.keycloak_replicas
    selector {
      match_labels = {
        app  = var.app
        role = var.app_role
      }
    }
    template {
      metadata {
        labels = {
          app  = var.app
          role = var.app_role
        }
      }
      spec {
        affinity {
          node_affinity {
            required_during_scheduling_ignored_during_execution {
              node_selector_term {
                match_expressions {
                  key = "topology.kubernetes.io/zone"
                  # place other pods in other zones that are separate from nfs zone:
                  operator = "NotIn"
                  # operator = "In"
                  values = [var.nfs_chosen_node_zone]
                }
              }
            }
          }
        }

        # List of containers belonging to the pod
        termination_grace_period_seconds = 900
        container {
          image             = "${var.keycloak_container}${var.keycloak_image_tag}"
          name              = "keycloak-mysql-sso"
          image_pull_policy = "Always"
          port {
            container_port = var.keycloak_container_port
          }
          port {
            container_port = var.jolokia_container_port
          }
          env {
            name  = "KC_BOOTSTRAP_ADMIN_USERNAME"
            value = var.google_secret_manager_keycloak_bootstrap_admin_username_secret_data
          }
          env {
            name  = "KC_BOOTSTRAP_ADMIN_PASSWORD"
            value = var.google_secret_manager_keycloak_bootstrap_admin_password_secret_data
          }
          env {
            name  = "KC_HOSTNAME"
            value = var.keycloak_kc_hostname_url
          }

          # Optional: enable metrics to watch the pool
          env {
            name  = "KC_METRICS_ENABLED"
            value = "true"
          }
          env {
            name  = "KC_HEALTH_ENABLED"
            value = "true"
          }
          env {
            # MySQL lifetime (adjust if you changed wait_timeout)
            name  = "KC_DB_POOL_MAX_LIFETIME"
            value = "7h50m"
          }

          # Fixed-size pool (best practice)
          env {
            name  = "KC_DB_POOL_INITIAL_SIZE"
            value = "0"
          }
          env {
            name  = "KC_DB_POOL_MIN_SIZE"
            value = "0"
          }
          env {
            name  = "KC_DB_POOL_MAX_SIZE"
            value = "100"
          }
          env {
            name = "INTERNAL_POD_IP"
            value_from {
              field_ref {
                field_path = "status.podIP"
              }
            }
          }
          env {
            name  = "OPERATING_MODE"
            value = "clustered"
          }
          env {
            name  = "KC_DB"
            value = "mysql"
          }
          env {
            # KC_DB_URL: jdbc:mysql://mysql-service:3306/keycloak # if mysql is running in the same cluster and we can use the service name to connect to it. But in our case, we are connecting to an external mysql db, so we need to use the ip address of the mysql db instead of the service name..
            # KC_DB_URL: jdbc:mysql://<host>:3306/keycloak
            # KC_DB_URL: jdbc:mysql://${var.mysql_database_ip}:3306/keycloak?connectTimeout=10000&socketTimeout=30000
            name  = "KC_DB_URL"
            value = "jdbc:mysql://${var.mysql_database_ip}:3306/${var.google_secret_manager_mysql_database_secret_data}?connectTimeout=10000&socketTimeout=30000"
          }
          env {
            name  = "KC_DB_USER"
            value = var.google_secret_manager_mysql_username_secret_data
            #sensitivity = "sensitive" # mark this environment variable as sensitive to prevent it from being logged or exposed in error messages. This is important for security, especially when dealing with secrets like database credentials.
          }
          env {
            name  = "KC_DB_PASSWORD"
            value = var.google_secret_manager_mysql_password_secret_data
            #sensitivity = "sensitive" # mark this environment variable as sensitive to prevent it from being logged or exposed in error messages. This is important for security, especially when dealing with secrets like database credentials.
          }
          env {
            name  = "KC_DB_URL_DATABASE"
            value = var.google_secret_manager_mysql_database_secret_data
          }
          env {
            name  = "KC_DB_URL_HOST"
            value = var.mysql_database_ip
          }

          # For edge TLS termination (Ingress/Load Balancer), run keycloak-mysql over HTTP internally.
          env {
            name  = "KC_HTTP_ENABLED"
            value = "true"
          }
          env {
            name  = "KC_PROXY_HEADERS"
            value = "xforwarded"
          }
          env {
            name  = "KC_HOSTNAME_STRICT"
            value = "true"
          }
          args = ["start"]
          # we can add more env variables if needed, for example, to set up the database connection pool size, etc. Also we have more options for the `args` like below.
          # args = ["start"] for prod.
          # args = ["start-dev --import-realm"] for dev with realm import.
          # args = ["start-dev --import-realm --http-port=8080 --https-port=8443 --proxy=edge --hostname-strict=false --log-level=debug --metrics-enabled=true --health-enabled=true"]
          security_context {
            privileged = false
          }
          # specify the liveness and readiness probes for the container. This is important for Kubernetes to know when the container is healthy and ready to receive traffic.
          # The liveness probe checks if the Keycloak server is alive. If the server does not respond within the specified timeout or returns an error status code, Kubernetes will consider the container unhealthy and restart it.
        }
        restart_policy = "Always"
        dns_policy     = "ClusterFirst"
      }
    }
  }
}
