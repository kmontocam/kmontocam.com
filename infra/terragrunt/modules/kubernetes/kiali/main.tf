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

resource "kubectl_manifest" "console_ingress" {
  server_side_apply = true

  yaml_body = yamlencode({
    apiVersion = "networking.k8s.io/v1"
    kind       = "NetworkPolicy"
    metadata = {
      name      = "${local.name}-private-gateway"
      namespace = data.kubectl_manifest.namespace[var.namespace].name
    }
    spec = {
      podSelector = {
        matchLabels = {
          "app.kubernetes.io/name"     = local.name
          "app.kubernetes.io/instance" = local.name
        }
      }
      policyTypes = ["Ingress"]
      ingress = [{
        from = [{
          namespaceSelector = {
            matchLabels = { "kubernetes.io/metadata.name" = var.private_gateway.namespace }
          }
          podSelector = {
            matchLabels = { "gateway.networking.k8s.io/gateway-name" = var.private_gateway.name }
          }
        }]
        ports = [{ protocol = "TCP", port = 20001 }]
      }]
    }
  })
}

resource "helm_release" "kiali" {
  name       = local.name
  namespace  = data.kubectl_manifest.namespace[var.namespace].name
  repository = "https://kiali.org/helm-charts"
  chart      = "kiali-server"
  version    = var.chart_version
  atomic     = true

  values = [yamlencode({
    auth = {
      strategy = "openid"
      openid = {
        client_id      = var.oidc.client_id
        issuer_uri     = var.oidc.issuer_uri
        disable_rbac   = true
        username_claim = "email"
      }
    }
    server = {
      web_root   = "/"
      web_schema = "https"
      web_port   = "443"
      web_fqdn   = var.private_gateway.hostname
    }
    deployment = {
      secret_name         = var.oidc.secret_name
      view_only_mode      = true
      cluster_wide_access = false
      network_policy      = { enabled = false }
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

  depends_on = [kubectl_manifest.prometheus_client, kubectl_manifest.console_ingress]
}


resource "kubectl_manifest" "console_route" {
  server_side_apply = true

  yaml_body = yamlencode({
    apiVersion = "gateway.networking.k8s.io/v1"
    kind       = "HTTPRoute"
    metadata = {
      name      = helm_release.kiali.name
      namespace = helm_release.kiali.namespace
    }
    spec = {
      hostnames = [var.private_gateway.hostname]
      parentRefs = [{
        name        = var.private_gateway.name
        namespace   = var.private_gateway.namespace
        sectionName = var.private_gateway.listener
      }]
      rules = [{ backendRefs = [{ name = helm_release.kiali.name, port = 20001 }] }]
    }
  })
}
