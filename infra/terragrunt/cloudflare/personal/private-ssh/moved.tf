moved {
  from = kubernetes_service_v1.main
  to   = module.origin.kubernetes_service_v1.main
}

moved {
  from = kubernetes_endpoint_slice_v1.main
  to   = module.origin.kubernetes_endpoint_slice_v1.main
}

moved {
  from = kubernetes_config_map_v1_data.origin_dns
  to   = module.origin.kubernetes_config_map_v1_data.origin_dns[0]
}

moved {
  from = cloudflare_zero_trust_access_application.main
  to   = module.access.cloudflare_zero_trust_access_application.main
}

moved {
  from = cloudflare_zero_trust_network_hostname_route.main
  to   = module.access.cloudflare_zero_trust_network_hostname_route.main
}
