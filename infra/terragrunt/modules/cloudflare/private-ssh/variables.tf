variable "access_policy_name" {
  description = "Name of the reusable Access allow policy for enrolled WARP users."
  type        = string
  nullable    = false
}

variable "account_id" {
  description = "Cloudflare account ID."
  type        = string
  nullable    = false
}

variable "host_ipv4" {
  description = "LAN IPv4 address of the SSH host reachable from the connector."
  type        = string
  nullable    = false

  validation {
    condition     = can(cidrnetmask("${var.host_ipv4}/32"))
    error_message = "Enter the host's IPv4 address."
  }
}

variable "hostname" {
  description = "Private hostname that WARP clients use for SSH."
  type        = string
  nullable    = false
}

variable "kubeconfig_context" {
  description = "Kubeconfig context for the cluster that runs cloudflared."
  type        = string
  nullable    = false
}

variable "kubeconfig_path" {
  description = "Colon-separated kubeconfig paths for the target cluster."
  type        = string
  nullable    = false
}

variable "tunnel_id" {
  description = "ID of the existing Cloudflare tunnel."
  type        = string
  nullable    = false
}
