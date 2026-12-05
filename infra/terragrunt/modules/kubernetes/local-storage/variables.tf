variable "node_name" {
  description = "Kubernetes node with the mounted USB volumes."
  type        = string
  nullable    = false
}

variable "volumes" {
  description = "Static local PersistentVolumes reserved for named claims."
  type = map(object({
    capacity        = string
    claim_name      = string
    claim_namespace = string
    path            = string
  }))
  nullable = false
}
