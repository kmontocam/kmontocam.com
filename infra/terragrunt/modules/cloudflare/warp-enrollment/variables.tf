variable "account_id" {
  description = "Cloudflare account ID."
  type        = string
  nullable    = false
}

variable "enrollment_email" {
  description = "Exact email address allowed to enroll in personal WARP."
  type        = string
  sensitive   = true
  nullable    = false

  validation {
    condition     = can(regex("^[^@[:space:]]+@[^@[:space:]]+[.][^@[:space:]]+$", var.enrollment_email))
    error_message = "Enter one complete email address for device enrollment."
  }
}
