variable "account_id" {
  description = "Cloudflare account ID."
  type        = string
  nullable    = false
}

variable "access" {
  description = "Private hostname, service port and protocol, and the reusable Access allow policy."
  type = object({
    hostname    = string
    port        = number
    protocol    = optional(string, "tcp")
    policy_name = string
  })

  validation {
    condition     = contains(["tcp", "udp"], var.access.protocol)
    error_message = "The private destination protocol must be tcp or udp."
  }
}

variable "tunnel_id" {
  description = "ID of the existing Cloudflare tunnel."
  type        = string
  nullable    = false
}
