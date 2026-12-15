variable "istiod_values" {
  description = "Helm values in YAML for the Istio control plane."
  type        = string
  nullable    = false
}

variable "ztunnel_image" {
  description = "Digest-pinned ztunnel OCI image."
  type        = string
  nullable    = false
}
