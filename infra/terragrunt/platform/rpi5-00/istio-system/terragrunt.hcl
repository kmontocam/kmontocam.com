include "platform" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "${get_repo_root()}/infra/terragrunt/modules//kubernetes/istio-system"
}

inputs = {
  istiod_values = file("${get_repo_root()}/infra/kubernetes/istio/istiod-values.yaml")

  # Istio's release-1.32 build contains the ARM64 page-size fix from ztunnel#2323.
  # Return to a stable image once its release includes the fix.
  ztunnel_image = "ghcr.io/istio/testing/ztunnel@sha256:a158a1a3cce152b6a0cdeaf4bd34019f8b47e1cc4481604172a41061a0591c4a"
}

generate "helm" {
  path      = "helm-provider.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<-EOF_PROVIDER
    provider "helm" {
      repository_config_path = "$${path.module}/repositories.yaml"

      kubernetes = {
        config_paths   = local.kubeconfig_paths
        config_context = var.kubeconfig_context
      }
    }
  EOF_PROVIDER
}
