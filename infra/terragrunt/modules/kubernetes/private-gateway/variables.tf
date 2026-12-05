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
