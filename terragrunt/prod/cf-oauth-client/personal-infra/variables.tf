variable "account_id" {
  description = "ID of the personal Cloudflare account that owns the OAuth client."
  type        = string

  validation {
    condition     = can(regex("^[0-9a-fA-F]{32}$", var.account_id))
    error_message = "Set CLOUDFLARE_ACCOUNT_ID to the 32-character Cloudflare account ID."
  }
}

variable "cloudflare_api_token" {
  description = "Temporary Cloudflare API token with OAuth Client Read and Write permissions."
  type        = string
  sensitive   = true
  ephemeral   = true
}
