include "platform" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "${get_repo_root()}/infra/terragrunt/modules//kubernetes/local-storage"
}

inputs = {
  node_name = "rpi5-00"
  volumes = {
    namitia-db = {
      capacity        = "2Gi"
      claim_name      = "namitia-db-1"
      claim_namespace = "namitia"
      path            = "/mnt/usb-sdb1/namitia-db"
    }
  }
}
