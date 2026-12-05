variable "account_id" {
  description = "Cloudflare account ID."
  type        = string
  nullable    = false
}

variable "device_profile" {
  description = "Current WARP settings for the default device profile."
  type = object({
    allow_mode_switch     = optional(bool)
    allow_updates         = optional(bool)
    allowed_to_leave      = optional(bool)
    auto_connect          = optional(number)
    captive_portal        = optional(number)
    disable_auto_fallback = optional(bool)
    dns_search_suffixes = optional(list(object({
      suffix      = string
      description = optional(string)
    })))
    enable_device_credential_authentication = optional(bool)
    exclude = optional(list(object({
      address     = optional(string)
      description = optional(string)
      host        = optional(string)
    })))
    exclude_office_ips = optional(bool)
    include = optional(list(object({
      address     = optional(string)
      description = optional(string)
      host        = optional(string)
    })))
    register_interface_ip_with_dns = optional(bool)
    sccm_vpn_boundary_support      = optional(bool)
    service_mode_v2 = optional(object({
      mode = string
      port = optional(number)
    }))
    support_url          = optional(string)
    switch_locked        = optional(bool)
    tunnel_protocol      = optional(string)
    uninstall_protection = optional(bool)
  })
  nullable = false
}

variable "gateway_settings" {
  description = "Current Gateway configuration. Use the structure accepted by cloudflare_zero_trust_gateway_settings."
  type        = any
  nullable    = false
}

variable "gateway_device_settings" {
  description = "Account-wide WARP device settings for Gateway forwarding and trusted certificates."
  type = object({
    disable_for_time                      = number
    gateway_proxy_enabled                 = bool
    gateway_udp_proxy_enabled             = bool
    root_certificate_installation_enabled = bool
    use_zt_virtual_ip                     = bool
  })
  nullable = false
}

variable "organization" {
  description = "Current settings of the existing Zero Trust organization."
  type = object({
    name                                        = string
    auth_domain                                 = string
    allow_authenticate_via_warp                 = optional(bool)
    auto_redirect_to_identity                   = optional(bool)
    custom_pages                                = optional(map(string))
    deny_unmatched_requests                     = optional(bool)
    deny_unmatched_requests_exempted_zone_names = optional(list(string))
    disable_end_user_app_creation               = optional(bool)
    is_ui_read_only                             = optional(bool)
    login_design                                = optional(map(string))
    mfa_config = optional(object({
      allowed_authenticators        = optional(list(string))
      amr_matching_session_duration = optional(string)
      required_aaguids              = optional(string)
      session_duration              = optional(string)
    }))
    mfa_piv_key_requirements = optional(object({
      pin_policy          = optional(string)
      require_fips_device = optional(bool)
      ssh_key_size        = optional(list(number))
      ssh_key_type        = optional(list(string))
      touch_policy        = optional(string)
    }))
    mfa_required_for_all_apps          = optional(bool)
    session_duration                   = optional(string)
    strict_service_token_auth          = optional(bool)
    user_seat_expiration_inactive_time = optional(string)
    warp_auth_non_browser_401          = optional(bool)
    warp_auth_session_duration         = optional(string)
  })
  nullable = false

  validation {
    condition     = trimspace(var.organization.name) != "" && trimspace(var.organization.auth_domain) != ""
    error_message = "Use the recorded name and authentication domain of the existing organization."
  }
}
