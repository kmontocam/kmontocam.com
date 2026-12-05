resource "restful_resource" "this" {
  path            = "/accounts/${var.account_id}/oauth_clients"
  read_path       = "$(path)/$(body.client_id)"
  create_selector = "result"
  read_selector   = "result"
  update_method   = "PATCH"
  output_attrs    = ["client_id", "visibility"]

  body = {
    client_name = var.client_name
    grant_types = ["authorization_code", "refresh_token"]
    # The REST provider compares collection types in the saved request body.
    redirect_uris              = [for uri in var.redirect_uris : uri]
    response_types             = ["code"]
    scopes                     = [for scope in var.scopes : scope]
    token_endpoint_auth_method = "none"
  }

  lifecycle {
    postcondition {
      condition     = self.output.visibility == "private"
      error_message = "The Cloudflare OAuth client must have private visibility."
    }
  }
}
