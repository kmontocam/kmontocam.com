locals {
  port = 22
  policy_ids = [
    for policy in data.cloudflare_zero_trust_access_policies.main.result : policy.id
    if policy.name == var.access_policy_name && policy.decision == "allow"
  ]
}

data "cloudflare_zero_trust_access_policies" "main" {
  account_id = var.account_id
}

resource "kubernetes_service_v1" "main" {
  metadata {
    name      = "ssh"
    namespace = "cloudflare"
  }

  spec {
    type = "ClusterIP"

    port {
      name        = "ssh"
      port        = local.port
      target_port = local.port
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
    addresses = [var.host_ipv4]
  }

  port {
    name         = "ssh"
    port         = local.port
    app_protocol = "ssh"
  }
}

resource "kubernetes_config_map_v1_data" "origin_dns" {
  metadata {
    name      = "coredns-custom"
    namespace = "kube-system"
  }

  field_manager = "private-ssh"
  data = {
    "private-ssh.override" = "rewrite stop name exact ${var.hostname}. ${kubernetes_service_v1.main.metadata[0].name}.${kubernetes_service_v1.main.metadata[0].namespace}.svc.cluster.local."
  }
}

resource "cloudflare_zero_trust_access_application" "main" {
  account_id           = var.account_id
  name                 = var.hostname
  type                 = "self_hosted"
  app_launcher_visible = false

  destinations = [{
    type        = "private"
    hostname    = var.hostname
    l4_protocol = "tcp"
    port_range  = tostring(local.port)
  }]

  policies = [for id in local.policy_ids : {
    id         = id
    precedence = 1
  }]

  lifecycle {
    precondition {
      condition     = length(local.policy_ids) == 1
      error_message = "Expected exactly one matching WARP Access allow policy."
    }
  }
}

resource "cloudflare_zero_trust_network_hostname_route" "main" {
  account_id = var.account_id
  hostname   = var.hostname
  tunnel_id  = var.tunnel_id

  depends_on = [
    cloudflare_zero_trust_access_application.main,
    kubernetes_config_map_v1_data.origin_dns,
    kubernetes_endpoint_slice_v1.main,
  ]
}
