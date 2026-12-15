terraform_binary = "tofu"

inputs = {
  kubeconfig_path    = coalesce(get_env("KUBECONFIG_PATH", ""), get_env("KUBECONFIG", ""), "~/.kube/config")
  kubeconfig_context = coalesce(get_env("KUBECONFIG_CONTEXT", ""), "rpi5-k3s-cluster")
}

generate "backend" {
  path      = "backend.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<-EOF_BACKEND
    terraform {
      backend "s3" {
        bucket              = "s3b-kmontocam-core-prod"
        key                 = "tfstate/platform/${path_relative_to_include()}/terraform.tfstate"
        region              = "us-east-1"
        allowed_account_ids = ["156041422035"]
        encrypt             = true
        use_lockfile        = true
      }
    }
  EOF_BACKEND
}

generate "kubeconfig" {
  path      = "kubeconfig.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<-EOF_PROVIDER
    variable "kubeconfig_context" {
      description = "Kubeconfig context for the target K3s cluster."
      type        = string
      nullable    = false

      validation {
        condition     = trimspace(var.kubeconfig_context) != ""
        error_message = "Specify the kubeconfig context for the target cluster."
      }
    }

    variable "kubeconfig_path" {
      description = "Absolute kubeconfig paths for the target K3s cluster, separated by colons."
      type        = string
      nullable    = false

      validation {
        condition = (
          length(compact(split(":", var.kubeconfig_path))) > 0 &&
          alltrue([
            for path in compact(split(":", var.kubeconfig_path)) :
            startswith(pathexpand(path), "/")
          ])
        )
        error_message = "Specify absolute kubeconfig paths or paths beginning with ~/."
      }
    }

    locals {
      kubeconfig_paths = [for path in compact(split(":", var.kubeconfig_path)) : pathexpand(path)]
    }

    provider "kubectl" {
      config_paths   = local.kubeconfig_paths
      config_context = var.kubeconfig_context
    }
  EOF_PROVIDER
}
