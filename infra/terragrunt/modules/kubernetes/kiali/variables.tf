variable "chart_version" {
  description = "Kiali Server chart version."
  type        = string
  nullable    = false
}

variable "discovery_namespaces" {
  description = "Namespaces the Kiali Helm release can observe."
  type        = set(string)
  nullable    = false

  validation {
    condition     = length(var.discovery_namespaces) > 0
    error_message = "Include at least one namespace for Kiali to observe."
  }
}

variable "graph_hide_options" {
  description = "Additional graph Hide presets."
  type        = list(object({ description = string, expression = string }))
  default     = []
  nullable    = false
}

variable "namespace" {
  description = "Namespace for Kiali and its Prometheus client certificate."
  type        = string
  nullable    = false
}

variable "oidc" {
  description = "OpenID Connect client settings and the Secret mounted by Kiali."
  type = object({
    client_id   = string
    issuer_uri  = string
    secret_name = string
  })
  nullable = false
}

variable "private_gateway" {
  description = "Private gateway listener for the Kiali console."
  type = object({
    hostname  = string
    listener  = string
    name      = string
    namespace = string
  })
  nullable = false
}

variable "prometheus_issuer" {
  description = "Namespaced cert-manager Issuer that signs Prometheus client certificates."
  type        = string
  nullable    = false
}

variable "prometheus_url" {
  description = "HTTPS URL of the Prometheus query API."
  type        = string
  nullable    = false
}
