output "token" {
  description = "Credential for the service that uses this zone token."
  value       = cloudflare_account_token.this.value
  sensitive   = true
}
