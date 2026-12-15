include "cloudflare" {
  path           = find_in_parent_folders("terragrunt.cloudflare.hcl")
  expose         = true
  merge_strategy = "no_merge"
}

locals {
  inventory_scopes = ["access-acct.read", "access.read", "dns.read", "teams.read"]
  dashboard_scopes = [
    "access.write",
    "teams.write",
    "workers-routes.write",
    "workers-scripts.write",
    "zone.read",
  ]
  optional_scopes = concat(local.inventory_scopes, local.dashboard_scopes)
}

terraform_binary = "tofu"

terraform {
  source = "${get_terragrunt_dir()}/../../../modules//cloudflare/oauth-client"
}

remote_state = merge(include.cloudflare.remote_state, {
  config = merge(include.cloudflare.remote_state.config, {
    key          = "tfstate/cf-oauth-client/personal-infra/terraform.tfstate"
    use_lockfile = true
  })
})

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
  account_id      = get_env("CLOUDFLARE_ACCOUNT_ID", "")
  client_name     = "kmontocam Infra"
  redirect_uris   = ["http://127.0.0.1:8977/callback"]
  scopes          = concat(["argotunnel.read", "argotunnel.write", "offline_access"], local.optional_scopes)
  optional_scopes = local.optional_scopes
}
