module "origin" {
  source = "../../../modules/kubernetes/k8ssvc"

  service = var.service
  dns = {
    name     = "private-ssh"
    hostname = var.access.hostname
  }
}

module "access" {
  source = "../../../modules/cloudflare/cfzac"

  account_id = var.account_id
  access     = var.access
  tunnel_id  = var.tunnel_id

  depends_on = [module.origin]
}
