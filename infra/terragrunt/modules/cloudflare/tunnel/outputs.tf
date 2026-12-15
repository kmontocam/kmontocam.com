output "tunnel_id" {
  description = "Tunnel UUID for route configuration."
  value       = cloudflare_zero_trust_tunnel_cloudflared.this.id
}
