output "account_id" {
  description = "Cloudflare account ID to use when signing in."
  value       = var.account_id
}

output "client_id" {
  description = "OAuth client ID for browser sign-in."
  value       = restful_resource.personal_infra.output.client_id
}
