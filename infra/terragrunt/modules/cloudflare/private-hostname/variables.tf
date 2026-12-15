variable "account_id" {
  description = "Cloudflare account that owns the tunnel."
  type        = string
}

variable "hostname" {
  description = "Hostname reachable through Cloudflare WARP."
  type        = string
}

variable "tunnel_id" {
  description = "Existing Cloudflare tunnel UUID."
  type        = string
}
