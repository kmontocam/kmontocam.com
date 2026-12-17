variable "account_id" {
  description = "Cloudflare account that owns the Access application."
  type        = string
  nullable    = false
}

variable "access" {
  description = "Cloudflare Access application and the existing sign-in policy."
  type = object({
    name                 = string
    auth_domain          = string
    identity_provider_id = string
    policy_name          = string
    redirect_uri         = string
  })
  nullable = false
}

variable "secret" {
  description = "Kubernetes Secret that receives the OIDC client credential."
  type = object({
    namespace = string
    name      = string
    key       = string
  })
  nullable = false
}
