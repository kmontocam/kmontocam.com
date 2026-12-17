include "platform" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "${get_repo_root()}/infra/terragrunt/modules//kubernetes/cnpg"
}

locals {
  projects = read_terragrunt_config(get_env("RPI5_PROJECT_CONFIG")).locals
}

inputs = {
  chart_version   = "0.29.2"
  operator_values = file("${get_terragrunt_dir()}/values.yaml")
  postgres_image  = "ghcr.io/cloudnative-pg/postgresql:18.7-minimal-trixie@sha256:84dec7a9ef8f378ce785742f66dd5659ebcae8674c062298e74d8d3672dfebab"
  pgmq_image      = "ghcr.io/pgmq/pg18-pgmq:v1.13.2@sha256:b13bdbe173273d10001549ac711e8fff81e503b5987c96066e055471f21b2440"
  pgvector_image = "ghcr.io/cloudnative-pg/pgvector:0.8.7-18-trixie@sha256:15b5b18ae018529f6b68045affa6cbeb36bbda63079451a215e51b3ae85b64a7"
  storage_size    = "2Gi"

  database_monitoring_queries = try(local.projects.database_monitoring_queries, {})
  database_roles              = local.projects.database_roles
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