variable "chart_version" {
  description = "Version of the cert-manager Helm chart."
  type        = string
}

variable "dns01_recursive_nameservers" {
  description = "Public recursive resolvers for ACME DNS-01 self-checks."
  type        = list(string)
}
