terraform_binary = "tofu"

dependencies {
  paths = ["../istio-system"]
}

inputs = {
  listeners = {
    namitia-api = {
      hostname        = "api.namitia.dev"
      namespace       = "namitia"
      tls_secret_name = "api-namitia-dev-tls"
    }
  }
}

generate "backend" {
  path      = "backend.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<-EOF_BACKEND
    terraform {
      backend "s3" {
        bucket              = "s3b-kmontocam-core-prod"
        key                 = "tfstate/platform/rpi5-00/private-gateway/terraform.tfstate"
        region              = "us-east-1"
        allowed_account_ids = ["156041422035"]
        encrypt             = true
        use_lockfile        = true
      }
    }
  EOF_BACKEND
}
