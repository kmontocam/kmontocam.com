resource "helm_release" "main" {
  name      = "cnpg-operator"
  namespace = "cnpg-system"
  chart     = "https://github.com/cloudnative-pg/charts/releases/download/cloudnative-pg-v${var.chart_version}/cloudnative-pg-${var.chart_version}.tgz"
  version   = var.chart_version
  atomic    = true
  timeout   = 600
  values    = [var.operator_values]

  lifecycle {
    prevent_destroy = true
  }
}
