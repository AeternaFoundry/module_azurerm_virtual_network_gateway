variable "virtual_network_gateways" {
  description = <<EOT
Map of virtual_network_gateways, attributes below
Required:
    - location
    - name
    - resource_group_name
    - sku
    - type
    - ip_configuration (block):
        - name (optional)
        - private_ip_address_allocation (optional)
        - public_ip_address_id (optional)
        - subnet_id (required)
Optional:
    - active_active
    - bgp_enabled
    - bgp_route_translation_for_nat_enabled
    - default_local_network_gateway_id
    - dns_forwarding_enabled
    - edge_zone
    - generation
    - ip_sec_replay_protection_enabled
    - maximum_scale_unit
    - minimum_scale_unit
    - private_ip_address_enabled
    - remote_vnet_traffic_enabled
    - tags
    - virtual_wan_traffic_enabled
    - vpn_type
    - bgp_settings (block):
        - asn (optional)
        - peer_weight (optional)
        - peering_addresses (optional, block):
            - apipa_addresses (optional)
            - ip_configuration_name (optional)
    - custom_route (block):
        - address_prefixes (optional)
    - policy_group (block):
        - is_default (optional)
        - name (required)
        - policy_member (required, block):
            - name (required)
            - type (required)
            - value (required)
        - priority (optional)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
    - vpn_client_configuration (block):
        - aad_audience (optional)
        - aad_issuer (optional)
        - aad_tenant (optional)
        - address_space (required)
        - ipsec_policy (optional, block):
            - dh_group (required)
            - ike_encryption (required)
            - ike_integrity (required)
            - ipsec_encryption (required)
            - ipsec_integrity (required)
            - pfs_group (required)
            - sa_data_size_in_kilobytes (required)
            - sa_lifetime_in_seconds (required)
        - radius_server (optional, block):
            - address (required)
            - score (required)
            - secret (required)
        - radius_server_address (optional)
        - radius_server_secret (optional)
        - revoked_certificate (optional, block):
            - name (required)
            - thumbprint (required)
        - root_certificate (optional, block):
            - name (required)
            - public_cert_data (required)
        - virtual_network_gateway_client_connection (optional, block):
            - address_prefixes (required)
            - name (required)
            - policy_group_names (required)
        - vpn_auth_types (optional)
        - vpn_client_protocols (optional)
EOT

  type = map(object({
    location                              = string
    name                                  = string
    resource_group_name                   = string
    sku                                   = string
    type                                  = string
    active_active                         = optional(bool)
    bgp_enabled                           = optional(bool)
    bgp_route_translation_for_nat_enabled = optional(bool)
    default_local_network_gateway_id      = optional(string)
    dns_forwarding_enabled                = optional(bool)
    edge_zone                             = optional(string)
    generation                            = optional(string)
    ip_sec_replay_protection_enabled      = optional(bool)
    maximum_scale_unit                    = optional(number)
    minimum_scale_unit                    = optional(number)
    private_ip_address_enabled            = optional(bool)
    remote_vnet_traffic_enabled           = optional(bool)
    tags                                  = optional(map(string))
    virtual_wan_traffic_enabled           = optional(bool)
    vpn_type                              = optional(string)
    ip_configuration = list(object({
      name                          = optional(string)
      private_ip_address_allocation = optional(string)
      public_ip_address_id          = optional(string)
      subnet_id                     = string
    }))
    bgp_settings = optional(object({
      asn         = optional(number)
      peer_weight = optional(number)
      peering_addresses = optional(list(object({
        apipa_addresses       = optional(list(string))
        ip_configuration_name = optional(string)
      })))
    }))
    custom_route = optional(object({
      address_prefixes = optional(set(string))
    }))
    policy_group = optional(list(object({
      is_default = optional(bool)
      name       = string
      policy_member = list(object({
        name  = string
        type  = string
        value = string
      }))
      priority = optional(number)
    })))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
    vpn_client_configuration = optional(object({
      aad_audience  = optional(string)
      aad_issuer    = optional(string)
      aad_tenant    = optional(string)
      address_space = list(string)
      ipsec_policy = optional(object({
        dh_group                  = string
        ike_encryption            = string
        ike_integrity             = string
        ipsec_encryption          = string
        ipsec_integrity           = string
        pfs_group                 = string
        sa_data_size_in_kilobytes = number
        sa_lifetime_in_seconds    = number
      }))
      radius_server = optional(list(object({
        address = string
        score   = number
        secret  = string
      })))
      radius_server_address = optional(string)
      radius_server_secret  = optional(string)
      revoked_certificate = optional(list(object({
        name       = string
        thumbprint = string
      })))
      root_certificate = optional(list(object({
        name             = string
        public_cert_data = string
      })))
      virtual_network_gateway_client_connection = optional(list(object({
        address_prefixes   = list(string)
        name               = string
        policy_group_names = list(string)
      })))
      vpn_auth_types       = optional(set(string))
      vpn_client_protocols = optional(set(string))
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.virtual_network_gateways : (
        length(v.ip_configuration) >= 1 && length(v.ip_configuration) <= 3
      )
    ])
    error_message = "Each ip_configuration list must contain between 1 and 3 items"
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_network_gateways : (
        v.bgp_settings == null || (v.bgp_settings.peering_addresses == null || (length(v.bgp_settings.peering_addresses) <= 2))
      )
    ])
    error_message = "Each peering_addresses list must contain at most 2 items"
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_network_gateways : (
        v.policy_group == null || alltrue([for item in v.policy_group : (length(item.policy_member) >= 1)])
      )
    ])
    error_message = "Each policy_member list must contain at least 1 items"
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_network_gateways : (
        length(v.name) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_network_gateways : (
        length(v.resource_group_name) <= 90
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) > 90]"
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_network_gateways : (
        !endswith(v.resource_group_name, ".")
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must not end with \".\"]"
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_network_gateways : (
        length(v.resource_group_name) != 0
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) == 0]"
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_network_gateways : (
        can(regex("^[-\\w._()]+$", v.resource_group_name))
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must match ^[-\\w._()]+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_network_gateways : (
        length(trimspace(v.location)) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_network_gateways : (
        contains(["ExpressRoute", "Vpn"], v.type)
      )
    ])
    error_message = "must be one of: \"ExpressRoute\", \"Vpn\""
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_network_gateways : (
        v.vpn_type == null || (contains(["PolicyBased", "RouteBased"], v.vpn_type))
      )
    ])
    error_message = "must be one of: \"PolicyBased\", \"RouteBased\""
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_network_gateways : (
        v.edge_zone == null || (length(v.edge_zone) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_network_gateways : (
        (contains(["Basic"], v.sku)) || (contains(["Basic", "Standard", "HighPerformance", "VpnGw1", "VpnGw2", "VpnGw3", "VpnGw1AZ", "VpnGw2AZ", "VpnGw3AZ"], v.sku)) || (contains(["VpnGw2", "VpnGw3", "VpnGw4", "VpnGw5", "VpnGw2AZ", "VpnGw3AZ", "VpnGw4AZ", "VpnGw5AZ"], v.sku)) || (contains(["Standard", "HighPerformance", "UltraPerformance", "ErGw1AZ", "ErGw2AZ", "ErGw3AZ", "ErGwScale"], v.sku))
      )
    ])
    error_message = "any of: must be one of: \"Basic\"; must be one of: \"Basic\", \"Standard\", \"HighPerformance\", \"VpnGw1\", \"VpnGw2\", \"VpnGw3\", \"VpnGw1AZ\", \"VpnGw2AZ\", \"VpnGw3AZ\"; must be one of: \"VpnGw2\", \"VpnGw3\", \"VpnGw4\", \"VpnGw5\", \"VpnGw2AZ\", \"VpnGw3AZ\", \"VpnGw4AZ\", \"VpnGw5AZ\"; must be one of: \"Standard\", \"HighPerformance\", \"UltraPerformance\", \"ErGw1AZ\", \"ErGw2AZ\", \"ErGw3AZ\", \"ErGwScale\""
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_network_gateways : (
        v.generation == null || (contains(["Generation1", "Generation2", "None"], v.generation))
      )
    ])
    error_message = "must be one of: \"Generation1\", \"Generation2\", \"None\""
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_network_gateways : (
        alltrue([for item in v.ip_configuration : (item.private_ip_address_allocation == null || (contains(["Dynamic", "Static"], item.private_ip_address_allocation)))])
      )
    ])
    error_message = "must be one of: \"Dynamic\", \"Static\""
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_network_gateways : (
        alltrue([for item in v.ip_configuration : (item.public_ip_address_id == null || (can(regex("^(/[^/]+/[^/]+)+$", item.public_ip_address_id))))])
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_network_gateways : (
        v.policy_group == null || alltrue([for item in v.policy_group : (can(regex("^[a-zA-Z][a-zA-Z.\\-_]{0,78}[a-zA-Z_]{0,1}$", item.name)))])
      )
    ])
    error_message = "must be between 1 and 80 characters in length, must begin with a letter, end with a letter or underscore and contain only letters, periods, underscores and hyphens"
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_network_gateways : (
        v.policy_group == null || alltrue([for item in v.policy_group : (alltrue([for item in item.policy_member : (length(item.name) > 0)]))])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_network_gateways : (
        v.policy_group == null || alltrue([for item in v.policy_group : (alltrue([for item in item.policy_member : (contains(["AADGroupId", "CertificateGroupId", "RadiusAzureGroupId"], item.type))]))])
      )
    ])
    error_message = "must be one of: \"AADGroupId\", \"CertificateGroupId\", \"RadiusAzureGroupId\""
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_network_gateways : (
        v.policy_group == null || alltrue([for item in v.policy_group : (alltrue([for item in item.policy_member : (length(item.value) > 0)]))])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_network_gateways : (
        v.policy_group == null || alltrue([for item in v.policy_group : (item.priority == null || (item.priority >= 0))])
      )
    ])
    error_message = "must be at least 0"
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_network_gateways : (
        v.vpn_client_configuration == null || (v.vpn_client_configuration.virtual_network_gateway_client_connection == null || alltrue([for item in v.vpn_client_configuration.virtual_network_gateway_client_connection : (length(item.name) > 0)]))
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_network_gateways : (
        v.vpn_client_configuration == null || (v.vpn_client_configuration.virtual_network_gateway_client_connection == null || alltrue([for item in v.vpn_client_configuration.virtual_network_gateway_client_connection : (alltrue([for x in item.policy_group_names : can(regex("^[a-zA-Z][a-zA-Z.\\-_]{0,78}[a-zA-Z_]{0,1}$", x))]))]))
      )
    ])
    error_message = "must be between 1 and 80 characters in length, must begin with a letter, end with a letter or underscore and contain only letters, periods, underscores and hyphens"
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_network_gateways : (
        v.vpn_client_configuration == null || (v.vpn_client_configuration.virtual_network_gateway_client_connection == null || alltrue([for item in v.vpn_client_configuration.virtual_network_gateway_client_connection : (alltrue([for x in item.address_prefixes : length(x) > 0]))]))
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_network_gateways : (
        v.vpn_client_configuration == null || (v.vpn_client_configuration.ipsec_policy == null || (contains(["DHGroup1", "DHGroup14", "DHGroup2", "DHGroup24", "DHGroup2048", "ECP384", "ECP256", "None"], v.vpn_client_configuration.ipsec_policy.dh_group)))
      )
    ])
    error_message = "must be one of: \"DHGroup1\", \"DHGroup14\", \"DHGroup2\", \"DHGroup24\", \"DHGroup2048\", \"ECP384\", \"ECP256\", \"None\""
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_network_gateways : (
        v.vpn_client_configuration == null || (v.vpn_client_configuration.ipsec_policy == null || (contains(["AES192", "AES128", "AES256", "DES", "DES3", "GCMAES128", "GCMAES256"], v.vpn_client_configuration.ipsec_policy.ike_encryption)))
      )
    ])
    error_message = "must be one of: \"AES192\", \"AES128\", \"AES256\", \"DES\", \"DES3\", \"GCMAES128\", \"GCMAES256\""
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_network_gateways : (
        v.vpn_client_configuration == null || (v.vpn_client_configuration.ipsec_policy == null || (contains(["GCMAES128", "GCMAES256", "MD5", "SHA1", "SHA384", "SHA256"], v.vpn_client_configuration.ipsec_policy.ike_integrity)))
      )
    ])
    error_message = "must be one of: \"GCMAES128\", \"GCMAES256\", \"MD5\", \"SHA1\", \"SHA384\", \"SHA256\""
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_network_gateways : (
        v.vpn_client_configuration == null || (v.vpn_client_configuration.ipsec_policy == null || (contains(["AES192", "AES128", "AES256", "DES", "DES3", "GCMAES192", "GCMAES128", "GCMAES256", "None"], v.vpn_client_configuration.ipsec_policy.ipsec_encryption)))
      )
    ])
    error_message = "must be one of: \"AES192\", \"AES128\", \"AES256\", \"DES\", \"DES3\", \"GCMAES192\", \"GCMAES128\", \"GCMAES256\", \"None\""
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_network_gateways : (
        v.vpn_client_configuration == null || (v.vpn_client_configuration.ipsec_policy == null || (contains(["GCMAES192", "GCMAES128", "GCMAES256", "MD5", "SHA1", "SHA256"], v.vpn_client_configuration.ipsec_policy.ipsec_integrity)))
      )
    ])
    error_message = "must be one of: \"GCMAES192\", \"GCMAES128\", \"GCMAES256\", \"MD5\", \"SHA1\", \"SHA256\""
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_network_gateways : (
        v.vpn_client_configuration == null || (v.vpn_client_configuration.ipsec_policy == null || (contains(["ECP384", "ECP256", "None", "PFSMM", "PFS1", "PFS14", "PFS2", "PFS24", "PFS2048"], v.vpn_client_configuration.ipsec_policy.pfs_group)))
      )
    ])
    error_message = "must be one of: \"ECP384\", \"ECP256\", \"None\", \"PFSMM\", \"PFS1\", \"PFS14\", \"PFS2\", \"PFS24\", \"PFS2048\""
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_network_gateways : (
        v.vpn_client_configuration == null || (v.vpn_client_configuration.ipsec_policy == null || (v.vpn_client_configuration.ipsec_policy.sa_lifetime_in_seconds >= 300 && v.vpn_client_configuration.ipsec_policy.sa_lifetime_in_seconds <= 172799))
      )
    ])
    error_message = "must be between 300 and 172799"
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_network_gateways : (
        v.vpn_client_configuration == null || (v.vpn_client_configuration.ipsec_policy == null || (v.vpn_client_configuration.ipsec_policy.sa_data_size_in_kilobytes >= 1024 && v.vpn_client_configuration.ipsec_policy.sa_data_size_in_kilobytes <= 2147483647))
      )
    ])
    error_message = "must be between 1024 and 2147483647"
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_network_gateways : (
        v.vpn_client_configuration == null || (v.vpn_client_configuration.radius_server == null || alltrue([for item in v.vpn_client_configuration.radius_server : (length(item.secret) >= 1 && length(item.secret) <= 128)]))
      )
    ])
    error_message = "must be between 1 and 128 characters"
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_network_gateways : (
        v.vpn_client_configuration == null || (v.vpn_client_configuration.radius_server == null || alltrue([for item in v.vpn_client_configuration.radius_server : (item.score >= 1 && item.score <= 30)]))
      )
    ])
    error_message = "must be between 1 and 30"
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_network_gateways : (
        v.vpn_client_configuration == null || (v.vpn_client_configuration.vpn_auth_types == null || (alltrue([for x in v.vpn_client_configuration.vpn_auth_types : contains(["AAD", "Certificate", "Radius"], x)])))
      )
    ])
    error_message = "must be one of: \"AAD\", \"Certificate\", \"Radius\""
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_network_gateways : (
        v.vpn_client_configuration == null || (v.vpn_client_configuration.vpn_client_protocols == null || (alltrue([for x in v.vpn_client_configuration.vpn_client_protocols : contains(["IkeV2", "OpenVPN", "SSTP"], x)])))
      )
    ])
    error_message = "must be one of: \"IkeV2\", \"OpenVPN\", \"SSTP\""
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_network_gateways : (
        v.bgp_settings == null || (v.bgp_settings.peering_addresses == null || alltrue([for item in v.bgp_settings.peering_addresses : (item.ip_configuration_name == null || (length(item.ip_configuration_name) > 0))]))
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_network_gateways : (
        v.default_local_network_gateway_id == null || (can(regex("^(/[^/]+/[^/]+)+$", v.default_local_network_gateway_id)))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_network_gateways : (
        v.maximum_scale_unit == null || (v.maximum_scale_unit >= 1 && v.maximum_scale_unit <= 40)
      )
    ])
    error_message = "must be between 1 and 40"
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_network_gateways : (
        v.minimum_scale_unit == null || (v.minimum_scale_unit >= 1 && v.minimum_scale_unit <= 40)
      )
    ])
    error_message = "must be between 1 and 40"
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_network_gateways : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  # Note: 11 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

