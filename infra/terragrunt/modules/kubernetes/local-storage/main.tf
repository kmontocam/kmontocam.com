locals {
  storage_class = "usb-local"
}

resource "kubectl_manifest" "storage_class" {
  yaml_body = yamlencode({
    apiVersion        = "storage.k8s.io/v1"
    kind              = "StorageClass"
    metadata          = { name = local.storage_class }
    provisioner       = "kubernetes.io/no-provisioner"
    volumeBindingMode = "WaitForFirstConsumer"
  })
  server_side_apply = true
}

resource "kubectl_manifest" "volume" {
  for_each = var.volumes

  yaml_body = yamlencode({
    apiVersion = "v1"
    kind       = "PersistentVolume"
    metadata   = { name = each.key }
    spec = {
      accessModes                   = ["ReadWriteOnce"]
      capacity                      = { storage = each.value.capacity }
      persistentVolumeReclaimPolicy = "Retain"
      storageClassName              = local.storage_class
      volumeMode                    = "Filesystem"
      claimRef = {
        name      = each.value.claim_name
        namespace = each.value.claim_namespace
      }
      local = { path = each.value.path }
      nodeAffinity = {
        required = {
          nodeSelectorTerms = [{
            matchExpressions = [{
              key      = "kubernetes.io/hostname"
              operator = "In"
              values   = [var.node_name]
            }]
          }]
        }
      }
    }
  })
  server_side_apply = true

  depends_on = [kubectl_manifest.storage_class]

  lifecycle {
    prevent_destroy = true
  }
}
