terraform_binary = "tofu"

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
      description = "Absolute path to the kubeconfig for the target K3s cluster."
      type        = string
      nullable    = false

      validation {
        condition     = startswith(pathexpand(var.kubeconfig_path), "/")
        error_message = "Specify an absolute kubeconfig path."
      }
    }

    provider "kubectl" {
      config_path    = pathexpand(var.kubeconfig_path)
      config_context = var.kubeconfig_context
    }
  EOF_PROVIDER
}
