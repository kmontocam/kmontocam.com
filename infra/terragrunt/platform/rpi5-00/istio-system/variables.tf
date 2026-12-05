variable "istiod_values" {
  description = "Helm values in YAML for the Istio control plane."
  type        = string
  nullable    = false
}

variable "kubeconfig_context" {
  description = "Kubeconfig context for the K3s cluster on rpi5-00."
  type        = string
  nullable    = false

  validation {
    condition     = trimspace(var.kubeconfig_context) != ""
    error_message = "Specify the kubeconfig context for rpi5-00."
  }
}

variable "kubeconfig_path" {
  description = "Absolute path to the kubeconfig for rpi5-00."
  type        = string
  nullable    = false

  validation {
    condition     = startswith(pathexpand(var.kubeconfig_path), "/")
    error_message = "Specify an absolute kubeconfig path."
  }
}
