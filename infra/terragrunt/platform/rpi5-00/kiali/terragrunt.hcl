include "platform" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "${get_repo_root()}/infra/terragrunt/modules//kubernetes/kiali"
}

dependencies {
  paths = ["../cert-manager", "../istio-system"]
}

inputs = {
  chart_version        = "2.35.0"
  namespace            = "monitoring"
  discovery_namespaces = ["istio-system", "istio-ingress", "cnpg-system", "namitia", "namitia-tools"]
  prometheus_issuer    = "prometheus-ca"
  prometheus_url       = "https://prometheus.monitoring.svc.cluster.local:9090"
  graph_hide_options = [{
    description = "Hide Namitia tools"
    expression  = "namespace = namitia-tools"
  }]
}

generate "helm" {
  path      = "helm-provider.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<-EOF_PROVIDER
    provider "helm" {
      kubernetes = {
        config_paths   = local.kubeconfig_paths
        config_context = var.kubeconfig_context
      }
    }
  EOF_PROVIDER
}
