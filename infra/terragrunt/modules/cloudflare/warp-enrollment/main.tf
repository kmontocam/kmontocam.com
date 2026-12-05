resource "cloudflare_zero_trust_access_identity_provider" "passkeys" {
  account_id = var.account_id
  name       = "Passkeys"
  type       = "passkeys"
  config     = {}
}

resource "cloudflare_zero_trust_access_policy" "main" {
  account_id = var.account_id
  name       = "Personal WARP enrollment"
  decision   = "allow"

  include = [{
    email = { email = var.enrollment_email }
  }]
}

resource "cloudflare_zero_trust_access_application" "main" {
  account_id = var.account_id
  name       = "Warp Login App"
  type       = "warp"

  allowed_idps = [cloudflare_zero_trust_access_identity_provider.passkeys.id]

  policies = [{
    id         = cloudflare_zero_trust_access_policy.main.id
    precedence = 1
  }]
}
