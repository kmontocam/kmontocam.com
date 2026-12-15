variable "account_id" {
  description = "Cloudflare account ID."
  type        = string
  nullable    = false
}

variable "routes" {
  description = "Private hostnames mapped to the tunnel that resolves and reaches each origin."
  type = map(object({
    tunnel_id = string
    comment   = optional(string)
  }))
  default  = {}
  nullable = false
}
