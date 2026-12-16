resource "kubernetes_service_v1" "main" {
  metadata {
    name      = var.service.name
    namespace = var.service.namespace
  }

  spec {
    type = "ClusterIP"

    port {
      name        = var.service.port_name
      port        = var.service.port
      target_port = var.service.port
    }
  }
}

resource "kubernetes_endpoint_slice_v1" "main" {
  metadata {
    name      = kubernetes_service_v1.main.metadata[0].name
    namespace = kubernetes_service_v1.main.metadata[0].namespace
    labels = {
      "kubernetes.io/service-name"             = kubernetes_service_v1.main.metadata[0].name
      "endpointslice.kubernetes.io/managed-by" = "opentofu"
    }
  }

  address_type = "IPv4"

  endpoint {
    addresses = [var.service.address]
  }

  port {
    name         = var.service.port_name
    port         = var.service.port
    app_protocol = var.service.app_protocol
  }
}

resource "kubernetes_config_map_v1_data" "origin_dns" {
  count = var.dns == null ? 0 : 1

  metadata {
    name      = "coredns-custom"
    namespace = "kube-system"
  }

  field_manager = var.dns.name
  data = {
    "${var.dns.name}.override" = "rewrite stop name exact ${var.dns.hostname}. ${kubernetes_service_v1.main.metadata[0].name}.${kubernetes_service_v1.main.metadata[0].namespace}.svc.${var.dns.cluster_domain}."
  }
}
