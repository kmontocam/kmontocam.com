include "platform" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "${get_repo_root()}/infra/terragrunt/modules//kubernetes/istio-system"
}

inputs = {
  istiod_values = file("${get_repo_root()}/infra/kubernetes/istio/istiod-values.yaml")
}

generate "helm" {
  path      = "helm-provider.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<-EOF_PROVIDER
    provider "helm" {
      repository_config_path = "$${path.module}/repositories.yaml"

      kubernetes = {
        config_path    = pathexpand(var.kubeconfig_path)
        config_context = var.kubeconfig_context
      }
    }
  EOF_PROVIDER
}
