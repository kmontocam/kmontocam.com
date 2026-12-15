variable "certificate" {
  description = "DNS names and the cert-manager settings for the platform HTTPS certificate."
  type = object({
    dns_names    = set(string)
    dns_zone     = string
    secret_name  = string
    token_secret = string
  })
  nullable = false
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

  validation {
    condition = alltrue([
      for listener in values(var.listeners) :
      can(regex("^(\\*\\.)?[a-z0-9]([-a-z0-9]*[a-z0-9])?(\\.[a-z0-9]([-a-z0-9]*[a-z0-9])?)*$", listener.hostname))
    ])
    error_message = "Listener hostnames must be lowercase DNS names, with an optional leading wildcard."
  }
}
