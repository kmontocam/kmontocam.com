resource "helm_release" "main" {
  name      = "jenkins-ci"
  namespace = "jenkins"
  chart     = "https://github.com/jenkinsci/helm-charts/releases/download/jenkins-${var.chart_version}/jenkins-${var.chart_version}.tgz"
  version   = var.chart_version
  values    = [var.values]
  atomic    = true
  timeout   = 600

  lifecycle {
    prevent_destroy = true
  }
}
