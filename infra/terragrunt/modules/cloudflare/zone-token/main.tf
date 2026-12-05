data "cloudflare_zone" "this" {
  filter = {
    account = { id = var.account_id }
    name    = var.zone_name
    status  = "active"
  }

  lifecycle {
    postcondition {
      condition     = self.account.id == var.account_id && self.name == var.zone_name
      error_message = "The active DNS zone must belong to the configured Cloudflare account."
    }
  }
}

data "cloudflare_account_api_token_permission_groups_list" "this" {
  for_each = var.permissions

  account_id = var.account_id
  name       = urlencode(each.value)
  scope      = "com.cloudflare.api.account.zone"

  lifecycle {
    postcondition {
      condition     = length(self.result) == 1
      error_message = "Each permission name must resolve to one zone permission in the configured account."
    }
  }
}

resource "cloudflare_account_token" "this" {
  account_id = var.account_id
  name       = var.name

  policies = [{
    effect = "allow"
    permission_groups = [
      for group in data.cloudflare_account_api_token_permission_groups_list.this : {
        id = one(group.result).id
      }
    ]
    resources = jsonencode({
      "com.cloudflare.api.account.zone.${data.cloudflare_zone.this.id}" = "*"
    })
  }]
}
