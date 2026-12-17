locals {
  name               = "kiali"
  client_secret_name = "${local.name}-prometheus-client-tls"
  client_dns_name    = "${local.name}.${var.namespace}.svc.cluster.local"
  client_mount       = "/kiali-prometheus-tls"
}

data "kubectl_manifest" "namespace" {
  for_each = setunion(var.discovery_namespaces, [var.namespace])

  api_version = "v1"
  kind        = "Namespace"
  name        = each.key
}

resource "kubectl_manifest" "prometheus_client" {
  server_side_apply = true

  yaml_body = yamlencode({
    apiVersion = "cert-manager.io/v1"
    kind       = "Certificate"
    metadata = {
      name      = "${local.name}-prometheus-client"
      namespace = data.kubectl_manifest.namespace[var.namespace].name
    }
    spec = {
      secretName = local.client_secret_name
      dnsNames   = [local.client_dns_name]
      usages     = ["digital signature", "client auth"]
      issuerRef = {
        name = var.prometheus_issuer
        kind = "Issuer"
      }
    }
  })

  wait_for {
    condition {
      type   = "Ready"
      status = "True"
    }
  }
}

resource "helm_release" "kiali" {
  name       = local.name
  namespace  = data.kubectl_manifest.namespace[var.namespace].name
  repository = "https://kiali.org/helm-charts"
  chart      = "kiali-server"
  version    = var.chart_version
  atomic     = true

  values = [yamlencode({
    auth = { strategy = "token" }
    deployment = {
      view_only_mode      = true
      cluster_wide_access = false
      discovery_selectors = {
        default = [{
          matchExpressions = [{
            key      = "kubernetes.io/metadata.name"
            operator = "In"
            values   = [for name in sort(tolist(var.discovery_namespaces)) : data.kubectl_manifest.namespace[name].name]
          }]
        }]
      }
      custom_secrets = [{ name = local.client_secret_name, mount = local.client_mount }]
      # Load the issuer CA in the pod. Terraform never reads the generated Secret.
      custom_envs = [{ name = "SSL_CERT_FILE", value = "${local.client_mount}/ca.crt" }]
    }
    external_services = {
      grafana = { enabled = false }
      tracing = { enabled = false }
      prometheus = {
        enabled = true
        url     = var.prometheus_url
        auth = {
          type      = "none"
          cert_file = "${local.client_mount}/tls.crt"
          key_file  = "${local.client_mount}/tls.key"
        }
      }
    }
    kiali_feature_flags = {
      ui_defaults = {
        graph = {
          hide_options = concat([
            { description = "Hide healthy nodes", expression = "healthy" },
            { description = "Hide unknown nodes", expression = "name = unknown" },
          ], var.graph_hide_options)
        }
      }
    }
  })]

  depends_on = [kubectl_manifest.prometheus_client]
}
