locals {
  istio_namespace  = "istio-system"
  istio_repository = "https://blob.istio.io/istio-release/charts"
  istio_version    = "1.32.1"
}

data "http" "gateway_api" {
  url = "https://github.com/kubernetes-sigs/gateway-api/releases/download/v1.6.1/standard-install.yaml"

  lifecycle {
    postcondition {
      condition     = sha256(self.response_body) == "24d931f22abd8e40c973264319ead7cfa09d0fb7716b7ab1ee2ff174cb063a73"
      error_message = "The Gateway API standard manifests failed their checksum."
    }
  }
}

data "kubectl_file_documents" "gateway_api" {
  content = data.http.gateway_api.response_body
}

resource "kubectl_manifest" "gateway_api" {
  for_each = data.kubectl_file_documents.gateway_api.manifests

  yaml_body         = each.value
  server_side_apply = true
}

resource "helm_release" "istio_base" {
  name             = "istio-base"
  chart            = "${local.istio_repository}/base-${local.istio_version}.tgz"
  version          = local.istio_version
  namespace        = local.istio_namespace
  create_namespace = true
  atomic           = true

  set = [{
    name  = "defaultRevision"
    value = "default"
  }]

  depends_on = [kubectl_manifest.gateway_api]
}

resource "helm_release" "istiod" {
  name      = "istiod"
  chart     = "${local.istio_repository}/istiod-${local.istio_version}.tgz"
  version   = local.istio_version
  namespace = helm_release.istio_base.namespace
  atomic    = true
  values    = [var.istiod_values]
}
