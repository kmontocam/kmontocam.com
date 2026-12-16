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
  account_id           = var.account_id
  name                 = var.access.hostname
  type                 = "self_hosted"
  app_launcher_visible = false

  destinations = [{
    type        = "private"
    hostname    = var.access.hostname
    l4_protocol = var.access.protocol
    port_range  = tostring(var.access.port)
  }]

  policies = [for id in local.policy_ids : {
    id         = id
    precedence = 1
  }]

  lifecycle {
    precondition {
      condition     = length(local.policy_ids) == 1
      error_message = "Expected exactly one reusable Access allow policy with this name."
    }
  }
}

resource "cloudflare_zero_trust_network_hostname_route" "main" {
  account_id = var.account_id
  hostname   = var.access.hostname
  tunnel_id  = var.tunnel_id

  depends_on = [cloudflare_zero_trust_access_application.main]
}
