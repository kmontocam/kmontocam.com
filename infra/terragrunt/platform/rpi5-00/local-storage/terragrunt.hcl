include "platform" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "${get_repo_root()}/infra/terragrunt/modules//kubernetes/local-storage"
}

inputs = {
  node_name = "rpi5-00"
  volumes   = {}
}
