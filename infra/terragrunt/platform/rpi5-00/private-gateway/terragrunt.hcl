include "platform" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "${get_repo_root()}/infra/terragrunt/modules//kubernetes/private-gateway"
}

dependencies {
  paths = ["../istio-system"]
}

inputs = {
  listeners = {
    namitia-api = {
      hostname        = "api.namitia.dev"
      namespace       = "namitia"
      tls_secret_name = "api-namitia-dev-tls"
    }
  }
}
