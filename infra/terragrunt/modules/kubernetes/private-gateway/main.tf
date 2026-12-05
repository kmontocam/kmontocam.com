locals {
  namespace            = "istio-ingress"
  gateway_name         = "private"
  gateway_options_name = "private-gateway-options"
  gateway_service_dns  = "${local.gateway_name}-istio.${local.namespace}.svc.cluster.local."
  private_hostnames = toset([
    for listener in values(var.listeners) : listener.hostname
    if !startswith(listener.hostname, "*.")
  ])
}

resource "kubectl_manifest" "ingress_namespace" {
  yaml_body = yamlencode({
    apiVersion = "v1"
    kind       = "Namespace"
    metadata = {
      name = local.namespace
    }
  })
  server_side_apply = true
}

resource "kubectl_manifest" "gateway_options" {
  yaml_body = yamlencode({
    apiVersion = "v1"
    kind       = "ConfigMap"
    metadata = {
      name      = local.gateway_options_name
      namespace = local.namespace
    }
    data = {
      service = yamlencode({
        spec = {
          type = "ClusterIP"
        }
      })
      deployment = yamlencode({
        spec = {
          template = {
            metadata = {
              labels = {
                "devops.kmontocam.com/parse-logs" = "true"
              }
            }
          }
        }
      })
    }
  })
  server_side_apply = true

  depends_on = [kubectl_manifest.ingress_namespace]
}

resource "kubectl_manifest" "private_gateway" {
  yaml_body = yamlencode({
    apiVersion = "gateway.networking.k8s.io/v1"
    kind       = "Gateway"
    metadata = {
      name      = local.gateway_name
      namespace = local.namespace
    }
    spec = {
      gatewayClassName = "istio"
      infrastructure = {
        parametersRef = {
          group = ""
          kind  = "ConfigMap"
          name  = local.gateway_options_name
        }
      }
      listeners = [for name, listener in var.listeners : {
        name     = name
        hostname = listener.hostname
        port     = 443
        protocol = "HTTPS"
        tls = {
          mode = "Terminate"
          certificateRefs = [{
            group = ""
            kind  = "Secret"
            name  = listener.tls_secret_name
          }]
        }
        allowedRoutes = {
          kinds = [{ kind = "HTTPRoute" }]
          namespaces = {
            from = "Selector"
            selector = {
              matchLabels = {
                "kubernetes.io/metadata.name" = listener.namespace
              }
            }
          }
        }
      }]
    }
  })
  server_side_apply = true

  depends_on = [kubectl_manifest.gateway_options]
}

resource "kubectl_manifest" "private_gateway_telemetry" {
  yaml_body = yamlencode({
    apiVersion = "telemetry.istio.io/v1"
    kind       = "Telemetry"
    metadata = {
      name      = "private-access-logs"
      namespace = local.namespace
    }
    spec = {
      targetRefs = [{
        group = "gateway.networking.k8s.io"
        kind  = "Gateway"
        name  = local.gateway_name
      }]
      accessLogging = [{
        providers = [{ name = "private-gateway-json" }]
      }]
    }
  })
  server_side_apply = true

  depends_on = [kubectl_manifest.private_gateway]
}

resource "kubectl_manifest" "private_origin_dns" {
  count = length(local.private_hostnames) > 0 ? 1 : 0

  yaml_body = yamlencode({
    apiVersion = "v1"
    kind       = "ConfigMap"
    metadata = {
      name      = "coredns-custom"
      namespace = "kube-system"
    }
    data = {
      "private-gateway.override" = join("\n", [
        for hostname in local.private_hostnames :
        "rewrite stop name exact ${hostname}. ${local.gateway_service_dns}"
      ])
    }
  })
  server_side_apply = true

  lifecycle {
    prevent_destroy = true
  }

  depends_on = [kubectl_manifest.private_gateway]
}
