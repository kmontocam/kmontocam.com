output "client_id" {
  description = "Public OIDC client identifier for the Access application."
  value       = cloudflare_zero_trust_access_application.main.saas_app.client_id
}

output "issuer_uri" {
  description = "Issuer URL that the application uses for OIDC discovery."
  value       = "https://${var.access.auth_domain}/cdn-cgi/access/sso/oidc/${cloudflare_zero_trust_access_application.main.saas_app.client_id}"
}

output "secret_name" {
  description = "Name of the Kubernetes Secret holding the client credential."
  value       = kubectl_manifest.credential.name
}
