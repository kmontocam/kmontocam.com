include "platform" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "${get_repo_root()}/infra/terragrunt/modules//kubernetes/private-gateway"
}

dependencies {
  paths = ["../cert-manager", "../istio-system"]
}

locals {
  projects = read_terragrunt_config(get_env("RPI5_PROJECT_CONFIG")).locals
}

inputs = {
  certificate = {
    dns_names    = ["grafana.kmontocam.com", "jenkins.kmontocam.com", "kiali.kmontocam.com"]
    dns_zone     = "kmontocam.com"
    secret_name  = "private-services-kmontocam-com-tls"
    token_secret = "kmontocam-cert-manager-dns"
  }

  listeners = merge(local.projects.listeners, {
    grafana = {
      hostname        = "grafana.kmontocam.com"
      namespace       = "monitoring"
      tls_secret_name = "private-services-kmontocam-com-tls"
    }
    jenkins = {
      hostname        = "jenkins.kmontocam.com"
      namespace       = "jenkins"
      tls_secret_name = "private-services-kmontocam-com-tls"
    }
    kiali = {
      hostname        = "kiali.kmontocam.com"
      namespace       = "monitoring"
      tls_secret_name = "private-services-kmontocam-com-tls"
    }
  })
}
