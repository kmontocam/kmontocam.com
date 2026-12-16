include "cloudflare" {
  path = find_in_parent_folders("root.hcl")
}

locals {
  account = read_terragrunt_config(find_in_parent_folders("account.hcl")).locals
}

terraform {
  source = "${get_repo_root()}/infra/terragrunt/modules//cloudflare/private-ssh"
}

dependency "cluster_ingress" {
  config_path = "../cluster-ingress"
}

inputs = {
  account_id         = local.account.account_id
  access_policy_name = "Personal WARP enrollment"
  hostname           = "rpi5-00.kmontocam.com"
  host_ipv4          = "192.168.100.194"
  kubeconfig_context = coalesce(get_env("KUBECONFIG_CONTEXT", ""), "rpi5-k3s-cluster")
  kubeconfig_path    = coalesce(get_env("KUBECONFIG_PATH", ""), get_env("KUBECONFIG", ""), "~/.kube/config")
  tunnel_id          = dependency.cluster_ingress.outputs.tunnel_id
}
