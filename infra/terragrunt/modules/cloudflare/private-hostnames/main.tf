resource "cloudflare_zero_trust_network_hostname_route" "this" {
  for_each = var.routes

  account_id = var.account_id
  hostname   = each.key
  tunnel_id  = each.value.tunnel_id
  comment    = each.value.comment
}
