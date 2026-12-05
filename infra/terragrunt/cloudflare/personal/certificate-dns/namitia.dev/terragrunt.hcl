include "cloudflare" {
  path = find_in_parent_folders("root.hcl")
}

locals {
  account = read_terragrunt_config(find_in_parent_folders("account.hcl")).locals
}

terraform {
  source = "${get_repo_root()}/infra/terragrunt/modules//cloudflare/zone-token"
}

inputs = {
  account_id  = local.account.account_id
  name        = "namitia-dev-certificate-dns"
  permissions = ["DNS Write", "Zone Read"]
  zone_name   = "namitia.dev"
}
