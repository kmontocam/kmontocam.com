module "origin" {
  source = "../../../modules/kubernetes/external-service"

  service = var.service
  dns = {
    name     = "private-ssh"
    hostname = var.access.hostname
  }
}

module "access" {
  source = "../../../modules/cloudflare/private-application"

  account_id = var.account_id
  access     = var.access
  tunnel_id  = var.tunnel_id

  depends_on = [module.origin]
}
