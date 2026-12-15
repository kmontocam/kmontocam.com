terraform {
  required_version = "~> 1.13.0"

  required_providers {
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "~> 5.0"
    }
    kubectl = {
      source  = "alekc/kubectl"
      version = "~> 3.0"
    }
  }
}

resource "cloudflare_zero_trust_network_hostname_route" "main" {
  account_id = var.account_id
  hostname   = var.hostname
  tunnel_id  = var.tunnel_id
}
