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

variable "listeners" {
  description = "Private HTTPS listeners by name, with their permitted route namespace and TLS Secret in istio-ingress."
  type = map(object({
    hostname        = string
    namespace       = string
    tls_secret_name = string
  }))
  nullable = false

  validation {
    condition     = length(var.listeners) > 0
    error_message = "Declare at least one private listener."
  }
}
