include "platform" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "${get_repo_root()}/infra/terragrunt/modules//cloudflare/private-hostname"
}

dependencies {
  paths = ["../cloudflared", "../private-gateway", "../kiali"]
}

inputs = {
  account_id = get_env("CLOUDFLARE_ACCOUNT_ID", "")
  hostname   = "kiali.kmontocam.com"
  tunnel_id  = "0249596c-e7af-44d5-9834-b7f1011e3954"
}
