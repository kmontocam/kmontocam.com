include "cloudflare" {
  path           = find_in_parent_folders("root.hcl")
  expose         = true
  merge_strategy = "no_merge"
}

locals {
  account = read_terragrunt_config(find_in_parent_folders("account.hcl")).locals

  inventory_scopes = ["access-acct.read", "access.read", "dns.read", "teams.read"]
  dashboard_scopes = [
    "access.write",
    "teams.write",
    "workers-routes.write",
    "workers-scripts.write",
    "zone.read",
  ]
  certificate_dns_scopes = ["account-api-tokens.write", "dns.write"]
  optional_scopes        = concat(local.inventory_scopes, local.dashboard_scopes, local.certificate_dns_scopes)
}

terraform {
  source = "${get_repo_root()}/infra/terragrunt/modules//cloudflare/oauth-client"
}

generate "backend" {
  path      = include.cloudflare.generate.backend.path
  if_exists = include.cloudflare.generate.backend.if_exists
  contents  = include.cloudflare.generate.backend.contents
}

generate "provider" {
  path      = "providers.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<-EOF_PROVIDER
    provider "restful" {
      base_url = "https://api.cloudflare.com/client/v4"
      security = {
        http = {
          token = {
            token = var.cloudflare_api_token
          }
        }
      }
    }
  EOF_PROVIDER
}

inputs = {
  account_id      = local.account.account_id
  client_name     = "kmontocam Infra"
  redirect_uris   = ["http://127.0.0.1:8977/callback"]
  scopes          = concat(["argotunnel.read", "argotunnel.write", "offline_access"], local.optional_scopes)
  optional_scopes = local.optional_scopes
}
