locals {
  name       = "cloudflared"
  namespace  = "cloudflare"
  labels     = { "app.kubernetes.io/name" = local.name }
  token_name = "cluster-ingress-token"
}

resource "kubectl_manifest" "namespace" {
  yaml_body = yamlencode({
    apiVersion = "v1"
    kind       = "Namespace"
    metadata   = { name = local.namespace }
  })
  server_side_apply = true
}

resource "kubectl_manifest" "deployment" {
  yaml_body = yamlencode({
    apiVersion = "apps/v1"
    kind       = "Deployment"
    metadata = {
      name      = local.name
      namespace = local.namespace
      labels    = local.labels
    }
    spec = {
      replicas = 1
      selector = {
        matchLabels = local.labels
      }
      template = {
        metadata = { labels = local.labels }
        spec = {
          automountServiceAccountToken = false
          containers = [{
            name  = local.name
            image = var.image
            args  = ["tunnel", "--no-autoupdate", "--metrics", "0.0.0.0:2000", "run"]
            env = [{
              name = "TUNNEL_TOKEN"
              valueFrom = {
                secretKeyRef = {
                  name = local.token_name
                  key  = "token"
                }
              }
            }]
            readinessProbe = {
              httpGet = {
                path = "/ready"
                port = 2000
              }
            }
            securityContext = {
              allowPrivilegeEscalation = false
              capabilities             = { drop = ["ALL"] }
              readOnlyRootFilesystem   = true
              runAsNonRoot             = true
              runAsUser                = 65532
              seccompProfile           = { type = "RuntimeDefault" }
            }
          }]
        }
      }
    }
  })
  server_side_apply = true

  depends_on = [kubectl_manifest.namespace]
}
