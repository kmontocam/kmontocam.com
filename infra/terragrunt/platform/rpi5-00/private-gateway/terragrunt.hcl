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
  listeners = merge(local.projects.listeners, {
    jenkins = {
      hostname        = "devops.kmontocam.com"
      namespace       = "jenkins"
      tls_secret_name = "devops-kmontocam-com-tls"
    }
  })
}
