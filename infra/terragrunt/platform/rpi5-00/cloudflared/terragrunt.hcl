include "platform" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "${get_repo_root()}/infra/terragrunt/modules//kubernetes/cloudflared"
}

inputs = {
  image = "docker.io/cloudflare/cloudflared:2026.12.0@sha256:9279d09c5f587cdbab2ae8caceb5ea6a9b887e003973d8af2056177e51ff5640"
}
