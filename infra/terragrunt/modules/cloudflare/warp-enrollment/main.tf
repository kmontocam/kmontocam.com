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
  name       = "WARP device enrollment"
  type       = "warp"

  policies = [{
    id         = cloudflare_zero_trust_access_policy.main.id
    precedence = 1
  }]
}
