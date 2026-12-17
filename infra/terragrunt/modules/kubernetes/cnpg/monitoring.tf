resource "kubectl_manifest" "monitoring_query" {
  for_each = var.database_monitoring_queries

  yaml_body = yamlencode({
    apiVersion = "v1"
    kind       = "ConfigMap"
    metadata = {
      name      = each.key
      namespace = helm_release.main.namespace
      labels    = { "cnpg.io/reload" = "true" }
    }
    data = { queries = each.value }
  })

  server_side_apply = true
}
