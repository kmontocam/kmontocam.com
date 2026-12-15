locals {
  istio_namespace  = "istio-system"
  istio_repository = "https://blob.istio.io/istio-release/charts"
  istio_version    = "1.32.1"
}

data "http" "gateway_api" {
  url = "https://github.com/kubernetes-sigs/gateway-api/releases/download/v1.7.0/standard-install.yaml"

  lifecycle {
    postcondition {
      condition     = sha256(self.response_body) == "4e2602c4cbe1afbc394d86f4ac6522e1a5263b01133bba1e40a6d1a549e753a1"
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

resource "helm_release" "istio_cni" {
  name      = "istio-cni"
  chart     = "${local.istio_repository}/cni-${local.istio_version}.tgz"
  version   = local.istio_version
  namespace = helm_release.istiod.namespace
  atomic    = true

  set = [
    {
      name  = "profile"
      value = "ambient"
    },
    {
      name  = "global.platform"
      value = "k3s"
    },
  ]
}

resource "helm_release" "ztunnel" {
  name      = "ztunnel"
  chart     = "${local.istio_repository}/ztunnel-${local.istio_version}.tgz"
  version   = local.istio_version
  namespace = helm_release.istiod.namespace
  atomic    = true

  set = [{
    name  = "image"
    value = var.ztunnel_image
  }]

  depends_on = [helm_release.istio_cni]
}
