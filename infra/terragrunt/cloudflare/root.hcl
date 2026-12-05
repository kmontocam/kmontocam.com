terraform_binary = "tofu"

generate "backend" {
  path      = "backend.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<-HCL
    terraform {
      backend "s3" {
        bucket              = "s3b-kmontocam-core-prod"
        key                 = "tfstate/cloudflare/${path_relative_to_include()}/terraform.tfstate"
        region              = "us-east-1"
        allowed_account_ids = ["156041422035"]
        encrypt             = true
        use_lockfile        = true
      }
    }
  HCL
}

generate "provider" {
  path      = "providers.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<-HCL
    provider "cloudflare" {}
  HCL
}
