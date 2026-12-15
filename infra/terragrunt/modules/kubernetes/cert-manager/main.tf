resource "helm_release" "main" {
  name             = "cert-manager"
  namespace        = "cert-manager"
  repository       = "oci://quay.io/jetstack/charts"
  chart            = "cert-manager"
  version          = var.chart_version
  create_namespace = true
  atomic           = true

  values = [yamlencode({
    extraArgs = [
      "--dns01-recursive-nameservers-only",
      "--dns01-recursive-nameservers=${join(",", var.dns01_recursive_nameservers)}",
    ]
  })]

  set = [{
    name  = "crds.enabled"
    value = "true"
  }]
}
