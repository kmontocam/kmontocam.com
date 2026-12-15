variable "account_id" {
  description = "Cloudflare account ID."
  type        = string
  nullable    = false
}

variable "config_source" {
  description = "Where Cloudflare reads the tunnel configuration."
  type        = string
  default     = "cloudflare"
  nullable    = false

  validation {
    condition     = contains(["cloudflare", "local"], var.config_source)
    error_message = "Use cloudflare or local for the tunnel configuration source."
  }
}

variable "name" {
  description = "Tunnel name in Cloudflare."
  type        = string
  nullable    = false
}

variable "public_ingress" {
  description = "Public hostnames forwarded to the same Istio origin by a remotely managed tunnel."
  type = object({
    hostnames = set(string)
    origin    = string
  })
  default = null

  validation {
    condition = var.public_ingress == null ? true : (
      length(var.public_ingress.hostnames) > 0 &&
      can(regex("^https?://", var.public_ingress.origin))
    )
    error_message = "List at least one public hostname and an HTTP or HTTPS origin."
  }
}

variable "records" {
  description = "Proxied CNAMEs keyed by hostname."
  type = map(object({
    comment = optional(string)
    tags    = optional(set(string))
    settings = optional(object({
      flatten_cname = optional(bool)
      ipv4_only     = optional(bool)
      ipv6_only     = optional(bool)
    }))
  }))
  default  = {}
  nullable = false
}

variable "zone_id" {
  description = "Cloudflare zone ID for the public CNAMEs."
  type        = string
  default     = null

  validation {
    condition     = length(var.records) == 0 || can(regex("^[0-9a-f]{32}$", var.zone_id))
    error_message = "Supply the Cloudflare zone ID when managing CNAME records."
  }
}
