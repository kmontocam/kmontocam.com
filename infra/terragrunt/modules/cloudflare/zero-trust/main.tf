resource "cloudflare_zero_trust_organization" "this" {
  account_id                                  = var.account_id
  name                                        = var.organization.name
  auth_domain                                 = var.organization.auth_domain
  allow_authenticate_via_warp                 = var.organization.allow_authenticate_via_warp
  auto_redirect_to_identity                   = var.organization.auto_redirect_to_identity
  custom_pages                                = var.organization.custom_pages
  deny_unmatched_requests                     = var.organization.deny_unmatched_requests
  deny_unmatched_requests_exempted_zone_names = var.organization.deny_unmatched_requests_exempted_zone_names
  disable_end_user_app_creation               = var.organization.disable_end_user_app_creation
  is_ui_read_only                             = var.organization.is_ui_read_only
  login_design                                = var.organization.login_design
  mfa_config                                  = var.organization.mfa_config
  mfa_piv_key_requirements                    = var.organization.mfa_piv_key_requirements
  mfa_required_for_all_apps                   = var.organization.mfa_required_for_all_apps
  session_duration                            = var.organization.session_duration
  strict_service_token_auth                   = var.organization.strict_service_token_auth
  user_seat_expiration_inactive_time          = var.organization.user_seat_expiration_inactive_time
  warp_auth_non_browser_401                   = var.organization.warp_auth_non_browser_401
  warp_auth_session_duration                  = var.organization.warp_auth_session_duration

  lifecycle {
    prevent_destroy = true
    # The API returns null action and threshold for disabled inactivity enforcement.
    # The provider requires both fields if this block is set.
    ignore_changes = [service_token_inactivity]
  }
}

resource "cloudflare_zero_trust_device_default_profile" "this" {
  account_id                              = var.account_id
  allow_mode_switch                       = var.device_profile.allow_mode_switch
  allow_updates                           = var.device_profile.allow_updates
  allowed_to_leave                        = var.device_profile.allowed_to_leave
  auto_connect                            = var.device_profile.auto_connect
  captive_portal                          = var.device_profile.captive_portal
  disable_auto_fallback                   = var.device_profile.disable_auto_fallback
  dns_search_suffixes                     = var.device_profile.dns_search_suffixes
  enable_device_credential_authentication = var.device_profile.enable_device_credential_authentication
  exclude                                 = var.device_profile.exclude
  exclude_office_ips                      = var.device_profile.exclude_office_ips
  include                                 = var.device_profile.include
  register_interface_ip_with_dns          = var.device_profile.register_interface_ip_with_dns
  sccm_vpn_boundary_support               = var.device_profile.sccm_vpn_boundary_support
  service_mode_v2                         = var.device_profile.service_mode_v2
  support_url                             = var.device_profile.support_url
  switch_locked                           = var.device_profile.switch_locked
  tunnel_protocol                         = var.device_profile.tunnel_protocol
  uninstall_protection                    = var.device_profile.uninstall_protection

  lifecycle {
    prevent_destroy = true
  }
}

resource "cloudflare_zero_trust_gateway_settings" "this" {
  account_id = var.account_id
  settings   = var.gateway_settings

  lifecycle {
    prevent_destroy = true
  }
}

resource "cloudflare_zero_trust_device_settings" "main" {
  account_id                            = var.account_id
  disable_for_time                      = var.gateway_device_settings.disable_for_time
  gateway_proxy_enabled                 = var.gateway_device_settings.gateway_proxy_enabled
  gateway_udp_proxy_enabled             = var.gateway_device_settings.gateway_udp_proxy_enabled
  root_certificate_installation_enabled = var.gateway_device_settings.root_certificate_installation_enabled
  use_zt_virtual_ip                     = var.gateway_device_settings.use_zt_virtual_ip

  lifecycle {
    prevent_destroy = true
  }
}
