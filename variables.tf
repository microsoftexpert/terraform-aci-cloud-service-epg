variable "cloud_application_container_dn" {
  type        = string
  description = <<-EOT
    Distinguished Name (DN) of the parent Cloud Application Container this Cloud
    Service EPG is created under (resource aci_cloud_applicationcontainer, class
    cloudApp, DN format uni/tn-{name}/cloudapp-{name}). Wired to the Cloud Service
    EPG's cloud_application_container_dn — the only parent-referencing attribute
    this resource exposes (there is no generic parent_dn on this resource). Required
    — a Cloud Service EPG cannot exist outside a Cloud Application Container.
  EOT

  validation {
    condition     = can(regex("^uni/tn-[^/]+/cloudapp-[^/]+$", var.cloud_application_container_dn))
    error_message = "cloud_application_container_dn must be a Cloud Application Container DN of the form uni/tn-{tenant}/cloudapp-{name}."
  }
}

variable "cloud_service_epg" {
  description = <<-EOT
    The Cloud Service EPG to manage (resource aci_cloud_service_epg, class
    cloudSvcEPg, DN uni/tn-{tenant}/cloudapp-{app}/cloudsvcepg-{name}).

    A Cloud Service EPG represents a group of cloud-native or third-party service
    endpoints (e.g. an Azure SQL Server, Key Vault, or Storage account) reachable
    through the Cisco Cloud APIC policy model. It is supported on Cloud APIC only.
    The minimal call (only `name`) produces the secure default: public/private
    connectivity type "Public" left at the provider default, link-layer flooding
    disabled at the EPG level, and preferred-group membership excluded so the EPG
    never bypasses contract enforcement by default.

    object({
      name                    = string                                    # REQUIRED. EPG name; immutable — a change forces replacement. 1-64 chars.
      access_type             = optional(string, "Public")                 # Private | Public | PublicAndPrivate | Unknown.
      deployment_type         = optional(string, "Unknown")                # CloudNative | CloudNativeManaged | Third-party | Third-partyManaged | Unknown.
      flood_on_encap          = optional(string, "disabled")                # disabled | enabled. EPG-level L2 multicast/broadcast/link-local flood handling.
      label_match_criteria    = optional(string, "AtleastOne")             # All | AtleastOne | AtmostOne | None. Provider label match for this EPG.
      preferred_group_member  = optional(string, "exclude")                # exclude | include. Kept out of the preferred group (contract enforcement) by default.
      prio                    = optional(string, "unspecified")            # level1-level6 | unspecified. QoS priority class.
      cloud_service_epg_type  = optional(string, "Unknown")                # Azure-* service types | Custom | Unknown.
      custom_service_type     = optional(string, null)                    # Custom service type tag, used when cloud_service_epg_type = "Custom".
      azure_private_endpoint  = optional(string, null)                    # Naming override for the Azure Private Endpoint created from this EPG.
      annotation              = optional(string, "orchestrator:terraform") # ACI annotation marker; preserved so Terraform-managed objects are identifiable in APIC.
      name_alias              = optional(string, null)                    # Display alias shown in the APIC GUI.
      description             = optional(string, null)                    # Free-form description.

      # Classic (SDKv2) flat relations, modeled as typed inputs and rendered to the
      # provider's flat relation_* attributes in main.tf.
      relation_to_vrf = optional(object({                # relation_cloud_rs_cloud_epg_ctx (class fvCtx) — the EPG's VRF context. Required by the provider for a functioning EPG.
        vrf_dn = string
      }), null)
      relation_to_custom_qos_policy = optional(object({  # relation_fv_rs_cust_qos_pol (class qosCustomPol).
        qos_custom_policy_dn = string
      }), null)
      relation_to_graph_containers        = optional(list(string), []) # relation_fv_rs_graph_def (class vzGraphCont), by DN.
      relation_to_intra_epg_contracts     = optional(list(string), []) # relation_fv_rs_intra_epg (class vzBrCP) — moves the EPG to deny-all-within-epg when set.
      relation_to_taboo_contracts         = optional(list(string), []) # relation_fv_rs_prot_by (class vzTaboo), by DN.
      relation_to_contract_epg_containers = optional(list(string), []) # relation_fv_rs_prov_def (class vzCtrctEPgCont), by DN.
      relation_to_security_inherited_epgs = optional(list(string), []) # relation_fv_rs_sec_inherited (class fvEPg) — inherits security config from another EPG, by DN.

      consumed_contracts = optional(list(object({        # relation_fv_rs_cons (class vzBrCP) — contracts this EPG consumes.
        contract_dn = string
        prio        = optional(string, "unspecified")
      })), [])
      consumed_contract_interfaces = optional(list(object({ # relation_fv_rs_cons_if (class vzCPIf) — contract interfaces this EPG consumes.
        contract_interface_dn = string
        prio                  = optional(string, "unspecified")
      })), [])
      provided_contracts = optional(list(object({        # relation_fv_rs_prov (class vzBrCP) — contracts this EPG provides.
        contract_dn           = string
        prio                  = optional(string, "unspecified")
        label_match_criteria  = optional(string, "AtleastOne")
      })), [])
    })
  EOT

  type = object({
    name                   = string
    access_type            = optional(string, "Public")
    deployment_type        = optional(string, "Unknown")
    flood_on_encap         = optional(string, "disabled")
    label_match_criteria   = optional(string, "AtleastOne")
    preferred_group_member = optional(string, "exclude")
    prio                   = optional(string, "unspecified")
    cloud_service_epg_type = optional(string, "Unknown")
    custom_service_type    = optional(string, null)
    azure_private_endpoint = optional(string, null)
    annotation             = optional(string, "orchestrator:terraform")
    name_alias             = optional(string, null)
    description            = optional(string, null)

    relation_to_vrf = optional(object({
      vrf_dn = string
    }), null)
    relation_to_custom_qos_policy = optional(object({
      qos_custom_policy_dn = string
    }), null)
    relation_to_graph_containers        = optional(list(string), [])
    relation_to_intra_epg_contracts     = optional(list(string), [])
    relation_to_taboo_contracts         = optional(list(string), [])
    relation_to_contract_epg_containers = optional(list(string), [])
    relation_to_security_inherited_epgs = optional(list(string), [])

    consumed_contracts = optional(list(object({
      contract_dn = string
      prio        = optional(string, "unspecified")
    })), [])
    consumed_contract_interfaces = optional(list(object({
      contract_interface_dn = string
      prio                  = optional(string, "unspecified")
    })), [])
    provided_contracts = optional(list(object({
      contract_dn          = string
      prio                 = optional(string, "unspecified")
      label_match_criteria = optional(string, "AtleastOne")
    })), [])
  })

  validation {
    condition     = length(var.cloud_service_epg.name) >= 1 && length(var.cloud_service_epg.name) <= 64
    error_message = "cloud_service_epg.name must be 1-64 characters (the ACI managed-object name limit)."
  }
  validation {
    condition     = can(regex("^[a-zA-Z0-9_.:-]+$", var.cloud_service_epg.name))
    error_message = "cloud_service_epg.name may contain only letters, digits, and the characters _ . : - (ACI naming rules; no spaces)."
  }
  validation {
    condition     = contains(["Private", "Public", "PublicAndPrivate", "Unknown"], var.cloud_service_epg.access_type)
    error_message = "cloud_service_epg.access_type must be one of: Private, Public, PublicAndPrivate, Unknown."
  }
  validation {
    condition     = contains(["CloudNative", "CloudNativeManaged", "Third-party", "Third-partyManaged", "Unknown"], var.cloud_service_epg.deployment_type)
    error_message = "cloud_service_epg.deployment_type must be one of: CloudNative, CloudNativeManaged, Third-party, Third-partyManaged, Unknown."
  }
  validation {
    condition     = contains(["disabled", "enabled"], var.cloud_service_epg.flood_on_encap)
    error_message = "cloud_service_epg.flood_on_encap must be one of: disabled, enabled."
  }
  validation {
    condition     = contains(["All", "AtleastOne", "AtmostOne", "None"], var.cloud_service_epg.label_match_criteria)
    error_message = "cloud_service_epg.label_match_criteria must be one of: All, AtleastOne, AtmostOne, None."
  }
  validation {
    condition     = contains(["exclude", "include"], var.cloud_service_epg.preferred_group_member)
    error_message = "cloud_service_epg.preferred_group_member must be one of: exclude, include."
  }
  validation {
    condition     = contains(["level1", "level2", "level3", "level4", "level5", "level6", "unspecified"], var.cloud_service_epg.prio)
    error_message = "cloud_service_epg.prio must be one of: level1, level2, level3, level4, level5, level6, unspecified."
  }
  validation {
    condition = contains([
      "Azure-ADDS", "Azure-AksCluster", "Azure-ApiManagement", "Azure-ContainerRegistry",
      "Azure-CosmosDB", "Azure-Databricks", "Azure-KeyVault", "Azure-Redis", "Azure-SqlServer",
      "Azure-Storage", "Azure-StorageBlob", "Azure-StorageFile", "Azure-StorageQueue",
      "Azure-StorageTable", "Custom", "Unknown"
    ], var.cloud_service_epg.cloud_service_epg_type)
    error_message = "cloud_service_epg.cloud_service_epg_type must be one of: Azure-ADDS, Azure-AksCluster, Azure-ApiManagement, Azure-ContainerRegistry, Azure-CosmosDB, Azure-Databricks, Azure-KeyVault, Azure-Redis, Azure-SqlServer, Azure-Storage, Azure-StorageBlob, Azure-StorageFile, Azure-StorageQueue, Azure-StorageTable, Custom, Unknown."
  }
  validation {
    condition = alltrue([
      for c in var.cloud_service_epg.consumed_contracts :
      contains(["level1", "level2", "level3", "level4", "level5", "level6", "unspecified"], c.prio)
    ])
    error_message = "Every consumed_contracts[*].prio must be one of: level1, level2, level3, level4, level5, level6, unspecified."
  }
  validation {
    condition = alltrue([
      for c in var.cloud_service_epg.consumed_contract_interfaces :
      contains(["level1", "level2", "level3", "level4", "level5", "level6", "unspecified"], c.prio)
    ])
    error_message = "Every consumed_contract_interfaces[*].prio must be one of: level1, level2, level3, level4, level5, level6, unspecified."
  }
  validation {
    condition = alltrue([
      for c in var.cloud_service_epg.provided_contracts :
      contains(["level1", "level2", "level3", "level4", "level5", "level6", "unspecified"], c.prio)
    ])
    error_message = "Every provided_contracts[*].prio must be one of: level1, level2, level3, level4, level5, level6, unspecified."
  }
  validation {
    condition = alltrue([
      for c in var.cloud_service_epg.provided_contracts :
      contains(["All", "AtleastOne", "AtmostOne", "None"], c.label_match_criteria)
    ])
    error_message = "Every provided_contracts[*].label_match_criteria must be one of: All, AtleastOne, AtmostOne, None."
  }
}
