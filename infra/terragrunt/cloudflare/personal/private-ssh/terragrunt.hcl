include "cloudflare" {
  path = find_in_parent_folders("root.hcl")
}

locals {
  account  = read_terragrunt_config(find_in_parent_folders("account.hcl")).locals
  hostname = "rpi5-00.kmontocam.com"
  port     = 22
}

terraform {
  source = "${get_repo_root()}/infra/terragrunt//cloudflare/personal/private-ssh"
}

dependency "cluster_ingress" {
  config_path = "../cluster-ingress"
}

inputs = {
  account_id         = local.account.account_id
  kubeconfig_context = coalesce(get_env("KUBECONFIG_CONTEXT", ""), "rpi5-k3s-cluster")
  kubeconfig_path    = coalesce(get_env("KUBECONFIG_PATH", ""), get_env("KUBECONFIG", ""), "~/.kube/config")
  tunnel_id          = dependency.cluster_ingress.outputs.tunnel_id

  access = {
    hostname    = local.hostname
    port        = local.port
    policy_name = "Personal WARP enrollment"
  }

  service = {
    name         = "ssh"
    namespace    = "cloudflare"
    address      = "192.168.100.194"
    port         = local.port
    port_name    = "ssh"
    app_protocol = "ssh"
  }
}
