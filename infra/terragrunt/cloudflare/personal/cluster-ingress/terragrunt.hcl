include "cloudflare" {
  path = find_in_parent_folders("root.hcl")
}

locals {
  account = read_terragrunt_config(find_in_parent_folders("account.hcl")).locals
}

terraform {
  source = "${get_repo_root()}/infra/terragrunt/modules//cloudflare/tunnel"
}

inputs = {
  account_id = local.account.account_id
  name       = "rpi5-00-ingress"
}
