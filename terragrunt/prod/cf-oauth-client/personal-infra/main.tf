resource "restful_resource" "personal_infra" {
  path            = "/accounts/${var.account_id}/oauth_clients"
  read_path       = "$(path)/$(body.client_id)"
  create_selector = "result"
  read_selector   = "result"
  update_method   = "PATCH"
  output_attrs    = ["client_id", "visibility"]

  body = {
    client_name                = "kmontocam Infra"
    grant_types                = ["authorization_code", "refresh_token"]
    redirect_uris              = ["http://127.0.0.1:8977/callback"]
    response_types             = ["code"]
    scopes                     = ["argotunnel.read", "argotunnel.write", "offline_access"]
    token_endpoint_auth_method = "none"
  }

  lifecycle {
    postcondition {
      condition     = self.output.visibility == "private"
      error_message = "The personal Cloudflare OAuth client must have private visibility."
    }
  }
}
