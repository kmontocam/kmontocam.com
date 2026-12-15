include "platform" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "${get_repo_root()}/infra/terragrunt/modules//kubernetes/jenkins"
}

locals {
  projects = read_terragrunt_config(get_env("RPI5_PROJECT_CONFIG")).locals
  values   = yamldecode(file("${get_terragrunt_dir()}/values.yaml"))
}

inputs = {
  chart_version = "5.15.11"
  values = yamlencode(merge(local.values, {
    controller = merge(local.values.controller, {
      additionalExistingSecrets = local.projects.jenkins.additional_existing_secrets
      JCasC = merge(local.values.controller.JCasC, {
        configScripts = local.projects.jenkins.config_scripts
      })
    })
  }))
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