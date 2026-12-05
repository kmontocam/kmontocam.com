include "cloudflare" {
  path = find_in_parent_folders("root.hcl")
}

locals {
  account = read_terragrunt_config(find_in_parent_folders("account.hcl")).locals
}

terraform {
  source = "${get_repo_root()}/infra/terragrunt/modules//cloudflare/zero-trust"
}

inputs = {
  account_id = local.account.account_id
  organization = {
    auth_domain                                 = "kmontocam.cloudflareaccess.com"
    name                                        = "kmontocam.cloudflareaccess.com"
    is_ui_read_only                             = false
    allow_authenticate_via_warp                 = false
    warp_auth_non_browser_401                   = false
    disable_end_user_app_creation               = false
    deny_unmatched_requests                     = false
    strict_service_token_auth                   = true
    deny_unmatched_requests_exempted_zone_names = []
  }
  device_profile = {
    allow_mode_switch     = false
    allow_updates         = false
    allowed_to_leave      = true
    auto_connect          = 0
    captive_portal        = 180
    disable_auto_fallback = false
    service_mode_v2 = {
      mode = "warp"
    },
    support_url   = ""
    switch_locked = false
    exclude = [
      {
        address = "10.0.0.0/8"
      },
      {
        address = "100.64.0.0/10"
      },
      {
        address     = "169.254.0.0/16"
        description = "DHCP Unspecified"
      },
      {
        address = "172.16.0.0/12"
      },
      {
        address = "192.0.0.0/24"
      },
      {
        address = "192.168.0.0/16"
      },
      {
        address = "224.0.0.0/24"
      },
      {
        address = "240.0.0.0/4"
      },
      {
        address     = "255.255.255.255/32"
        description = "DHCP Broadcast"
      },
      {
        address     = "fe80::/10"
        description = "IPv6 Link Local"
      },
      {
        address = "fd00::/8"
      },
      {
        address = "ff01::/16"
      },
      {
        address = "ff02::/16"
      },
      {
        address = "ff03::/16"
      },
      {
        address = "ff04::/16"
      },
      {
        address = "ff05::/16"
      }
    ],
    exclude_office_ips                      = false
    dns_search_suffixes                     = []
    register_interface_ip_with_dns          = true
    sccm_vpn_boundary_support               = false
    uninstall_protection                    = false
    enable_device_credential_authentication = false
    tunnel_protocol                         = ""
  }
  gateway_device_settings = {
    disable_for_time                      = 0
    gateway_proxy_enabled                 = true
    gateway_udp_proxy_enabled             = false
    root_certificate_installation_enabled = false
    use_zt_virtual_ip                     = false
  }
  gateway_settings = {
    certificate = {
      id = "6ef11350-7743-4dcf-8bfd-8dfb2f40d015"
    },
    tls_decrypt = {
      enabled = false
    }
  }
}
