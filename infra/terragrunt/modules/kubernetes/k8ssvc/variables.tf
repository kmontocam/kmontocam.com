variable "dns" {
  description = "Optional exact hostname rewrite in the K3s CoreDNS configuration."
  type = object({
    name           = string
    hostname       = string
    cluster_domain = optional(string, "cluster.local")
  })
  default = null
}

variable "service" {
  description = "ClusterIP Service and its external IPv4 endpoint."
  type = object({
    name         = string
    namespace    = string
    address      = string
    port         = number
    port_name    = string
    app_protocol = string
  })

  validation {
    condition     = can(cidrnetmask("${var.service.address}/32"))
    error_message = "Enter the external endpoint's IPv4 address."
  }
}
