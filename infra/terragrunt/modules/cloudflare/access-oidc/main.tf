locals {
  policy_ids = [
    for policy in data.cloudflare_zero_trust_access_policies.main.result : policy.id
    if policy.name == var.access.policy_name && policy.decision == "allow"
  ]
}

data "cloudflare_zero_trust_access_policies" "main" {
  account_id = var.account_id
}

resource "cloudflare_zero_trust_access_application" "main" {
  account_id                = var.account_id
  name                      = var.access.name
  type                      = "saas"
  allowed_idps              = [var.access.identity_provider_id]
  app_launcher_visible      = false
  auto_redirect_to_identity = true

  policies = [for id in local.policy_ids : {
    id         = id
    precedence = 1
  }]

  saas_app = {
    auth_type             = "oidc"
    grant_types           = ["authorization_code_with_pkce"]
    access_token_lifetime = "8h"
    redirect_uris         = [var.access.redirect_uri]
    scopes                = ["openid", "email", "profile"]
  }

  lifecycle {
    precondition {
      condition     = length(local.policy_ids) == 1
      error_message = "Expected exactly one reusable Access allow policy with this name."
    }
  }
}

resource "kubectl_manifest" "credential" {
  server_side_apply = true
  sensitive_fields  = ["data"]

  yaml_body = yamlencode({
    apiVersion = "v1"
    kind       = "Secret"
    metadata = {
      name      = var.secret.name
      namespace = var.secret.namespace
    }
    type = "Opaque"
    data = {
      (var.secret.key) = base64encode(cloudflare_zero_trust_access_application.main.saas_app.client_secret)
    }
  })
}
