variable "account_id" {
  description = "ID of the Cloudflare account that owns the OAuth client."
  type        = string

  validation {
    condition     = can(regex("^[0-9a-fA-F]{32}$", var.account_id))
    error_message = "Set CLOUDFLARE_ACCOUNT_ID to the 32-character Cloudflare account ID."
  }
}

variable "client_name" {
  description = "Display name of the OAuth client in Cloudflare."
  type        = string
}

variable "cloudflare_api_token" {
  description = "Temporary Cloudflare API token with OAuth Client Read and Write permissions."
  type        = string
  sensitive   = true
  ephemeral   = true
}

variable "optional_scopes" {
  description = "Scopes the user may decline during OAuth consent."
  type        = list(string)
  default     = []

  validation {
    condition = alltrue([
      for scope in var.optional_scopes :
      contains(var.scopes, scope) && !contains(["openid", "offline", "offline_access"], scope)
    ])
    error_message = "Optional scopes must appear in scopes and exclude the protocol scopes."
  }
}

variable "redirect_uris" {
  description = "Redirect URIs allowed for this OAuth client."
  type        = list(string)
}

variable "scopes" {
  description = "Scopes requested by the OAuth client."
  type        = list(string)
}
