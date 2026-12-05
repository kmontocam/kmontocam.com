terraform_binary = "tofu"

inputs = {
  istiod_values = file("${get_repo_root()}/infra/kubernetes/istio/istiod-values.yaml")
}

generate "backend" {
  path      = "backend.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<-EOF_BACKEND
    terraform {
      backend "s3" {
        bucket              = "s3b-kmontocam-core-prod"
        key                 = "tfstate/platform/rpi5-00/istio-system/terraform.tfstate"
        region              = "us-east-1"
        allowed_account_ids = ["156041422035"]
        encrypt             = true
        use_lockfile        = true
      }
    }
  EOF_BACKEND
}
