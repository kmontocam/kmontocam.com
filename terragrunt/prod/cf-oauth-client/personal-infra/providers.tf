provider "restful" {
  base_url = "https://api.cloudflare.com/client/v4"
  security = {
    http = {
      token = {
        token = var.cloudflare_api_token
      }
    }
  }
}
