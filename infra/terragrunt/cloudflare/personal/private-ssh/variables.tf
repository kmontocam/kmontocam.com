variable "access" {
  description = "Private SSH hostname, port, and Access policy."
  type = object({
    hostname    = string
    port        = number
    policy_name = string
  })
}

variable "account_id" {
  description = "Cloudflare account ID."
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

variable "service" {
  description = "Kubernetes Service and endpoint for SSH."
  type = object({
    name         = string
    namespace    = string
    address      = string
    port         = number
    port_name    = string
    app_protocol = string
  })
}

variable "tunnel_id" {
  description = "ID of the existing Cloudflare tunnel."
  type        = string
  nullable    = false
}
