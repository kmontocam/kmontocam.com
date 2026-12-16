terraform {
  required_version = "~> 1.13.0"

  required_providers {
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "~> 5.0"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 3.2.0"
    }
  }
}

provider "kubernetes" {
  config_paths   = [for path in compact(split(":", var.kubeconfig_path)) : pathexpand(path)]
  config_context = var.kubeconfig_context
}
