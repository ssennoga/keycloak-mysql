resource "kubernetes_service" "keycloak-mysql-service" {
  metadata {
    name      = "keycloak-mysql"
    namespace = var.keycloak_namespace
    annotations = {
      "networking.gke.io/load-balancer-type" = "Internal"
    }
  }
  spec {
    # Route service traffic to pod with labels keys and values
    selector = {
      app  = var.app
      role = var.app_role
    }
    # List of ports that are exposed by this service
    port {
      port        = var.keycloak_service_port
      target_port = var.keycloak_container_port
    }
    # Determines how the service is exposed
    type = "ClusterIP"
  }
}