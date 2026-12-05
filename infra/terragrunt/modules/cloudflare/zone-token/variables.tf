variable "account_id" {
  description = "Cloudflare account that owns the token and the zone."
  type        = string
  nullable    = false
}

variable "name" {
  description = "Cloudflare account token name."
  type        = string
  nullable    = false
}

variable "permissions" {
  description = "Cloudflare zone permission group names."
  type        = set(string)
  nullable    = false

  validation {
    condition     = length(var.permissions) > 0
    error_message = "Specify at least one zone permission group."
  }
}

variable "zone_name" {
  description = "Active DNS zone that the token can access."
  type        = string
  nullable    = false
}
