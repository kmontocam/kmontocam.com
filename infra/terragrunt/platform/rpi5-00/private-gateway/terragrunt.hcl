include "platform" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "${get_repo_root()}/infra/terragrunt/modules//kubernetes/private-gateway"
}

dependencies {
  paths = ["../istio-system"]
}

locals {
  projects = read_terragrunt_config(get_env("RPI5_PROJECT_CONFIG")).locals
}

inputs = {
  listeners = local.projects.listeners
}
