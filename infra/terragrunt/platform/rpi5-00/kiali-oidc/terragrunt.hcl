include "platform" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "${get_repo_root()}/infra/terragrunt/modules//cloudflare/access-oidc"
}

inputs = {
  account_id = get_env("CLOUDFLARE_ACCOUNT_ID", "")
  access = {
    name                 = "Kiali"
    auth_domain          = "kmontocam.cloudflareaccess.com"
    identity_provider_id = "4a592ce7-f930-4cb1-9104-3733c17715f7"
    policy_name          = "Personal WARP enrollment"
    redirect_uri         = "https://kiali.kmontocam.com"
  }
  secret = {
    namespace = "monitoring"
    name      = "kiali-oidc"
    key       = "oidc-secret"
  }
}
