resource "cloudflare_zero_trust_tunnel_cloudflared" "this" {
  account_id = var.account_id
  name       = var.name
  config_src = var.config_source

  lifecycle {
    prevent_destroy = true
  }
}

resource "cloudflare_zero_trust_tunnel_cloudflared_config" "this" {
  for_each = var.public_ingress == null ? {} : { public = var.public_ingress }

  account_id = var.account_id
  tunnel_id  = cloudflare_zero_trust_tunnel_cloudflared.this.id
  config = {
    ingress = concat(
      [for hostname in each.value.hostnames : {
        hostname = hostname
        service  = each.value.origin
      }],
      [{ service = "http_status:404" }],
    )
  }

  lifecycle {
    precondition {
      condition     = var.config_source == "cloudflare"
      error_message = "Published ingress settings require a remotely managed tunnel."
    }
  }
}

resource "cloudflare_dns_record" "this" {
  for_each = var.records

  zone_id  = var.zone_id
  name     = each.key
  type     = "CNAME"
  content  = "${cloudflare_zero_trust_tunnel_cloudflared.this.id}.cfargotunnel.com"
  proxied  = true
  ttl      = 1
  comment  = each.value.comment
  tags     = each.value.tags
  settings = each.value.settings

  lifecycle {
    prevent_destroy = true
  }
}
