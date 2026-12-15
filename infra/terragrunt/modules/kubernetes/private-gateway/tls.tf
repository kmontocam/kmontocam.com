locals {
  acme_issuer_name = "private-services"
}

resource "kubectl_manifest" "issuer" {
  yaml_body = yamlencode({
    apiVersion = "cert-manager.io/v1"
    kind       = "Issuer"
    metadata = {
      name      = local.acme_issuer_name
      namespace = local.namespace
    }
    spec = {
      acme = {
        server = "https://acme-v02.api.letsencrypt.org/directory"
        privateKeySecretRef = {
          name = "private-services-acme"
        }
        solvers = [{
          selector = { dnsZones = [var.certificate.dns_zone] }
          dns01 = {
            cloudflare = {
              apiTokenSecretRef = {
                name = var.certificate.token_secret
                key  = "api-token"
              }
            }
          }
        }]
      }
    }
  })
  server_side_apply = true

  depends_on = [kubectl_manifest.ingress_namespace]
}

resource "kubectl_manifest" "certificate" {
  yaml_body = yamlencode({
    apiVersion = "cert-manager.io/v1"
    kind       = "Certificate"
    metadata = {
      name      = local.acme_issuer_name
      namespace = local.namespace
    }
    spec = {
      dnsNames   = sort(tolist(var.certificate.dns_names))
      secretName = var.certificate.secret_name
      issuerRef = {
        group = "cert-manager.io"
        kind  = "Issuer"
        name  = local.acme_issuer_name
      }
      privateKey = { rotationPolicy = "Always" }
    }
  })
  server_side_apply = true

  depends_on = [kubectl_manifest.issuer]
}
