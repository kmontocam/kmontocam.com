terraform {
  required_version = "~> 1.13.0"

  required_providers {
    helm = {
      source  = "hashicorp/helm"
      version = "~> 3.0"
    }
    kubectl = {
      source  = "alekc/kubectl"
      version = "~> 3.0"
    }
  }
}

resource "helm_release" "garage" {
  name             = "garage"
  namespace        = "garage"
  create_namespace = true
  repository       = "https://garagehq.deuxfleurs.fr/_helm"
  chart            = "garage"
  version          = var.chart_version
  values           = [var.values]
  atomic           = true
  timeout          = 600
}

variable "chart_version" {
  description = "Official Garage Helm chart version."
  type        = string
}

variable "values" {
  description = "Garage Helm values for the target cluster."
  type        = string
}
