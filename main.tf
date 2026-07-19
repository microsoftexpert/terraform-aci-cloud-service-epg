# ── Keystone: the Cloud Service EPG ─────────────────────────────────────────────
# The Cloud Service EPG (cloudSvcEPg) groups cloud-native or third-party service
# endpoints under a Cloud Application Container; its id is the Distinguished Name
# uni/tn-{tenant}/cloudapp-{app}/cloudsvcepg-{name}. `name` is immutable — a change
# forces a new EPG. This resource is classic (SDKv2): the parent is wired through
# its own real attribute, cloud_application_container_dn — there is no generic
# parent_dn or deprecated tenant_dn attribute on this resource — and relations are
# flat relation_* attributes / set-nested blocks, not typed relation_to_* objects.
resource "aci_cloud_service_epg" "this" {
  cloud_application_container_dn = var.cloud_application_container_dn
  name                           = var.cloud_service_epg.name

  access_type            = var.cloud_service_epg.access_type
  deployment_type        = var.cloud_service_epg.deployment_type
  flood_on_encap         = var.cloud_service_epg.flood_on_encap
  label_match_criteria   = var.cloud_service_epg.label_match_criteria
  preferred_group_member = var.cloud_service_epg.preferred_group_member
  prio                   = var.cloud_service_epg.prio
  cloud_service_epg_type = var.cloud_service_epg.cloud_service_epg_type
  custom_service_type    = var.cloud_service_epg.custom_service_type
  azure_private_endpoint = var.cloud_service_epg.azure_private_endpoint

  # Metadata tail.
  annotation  = var.cloud_service_epg.annotation
  name_alias  = var.cloud_service_epg.name_alias
  description = var.cloud_service_epg.description

  # Single-value classic relations, modeled as typed inputs and rendered to the
  # provider's flat relation_* string attributes. null leaves each unmanaged.
  relation_cloud_rs_cloud_epg_ctx = try(var.cloud_service_epg.relation_to_vrf.vrf_dn, null)
  relation_fv_rs_cust_qos_pol     = try(var.cloud_service_epg.relation_to_custom_qos_policy.qos_custom_policy_dn, null)

  # Multi-value classic relations (sets of DNs). Left null (unmanaged) when the
  # caller supplies no entries, so the module never fights provider-computed state.
  relation_fv_rs_graph_def = length(var.cloud_service_epg.relation_to_graph_containers) > 0 ? (
    var.cloud_service_epg.relation_to_graph_containers
  ) : null
  relation_fv_rs_intra_epg = length(var.cloud_service_epg.relation_to_intra_epg_contracts) > 0 ? (
    var.cloud_service_epg.relation_to_intra_epg_contracts
  ) : null
  relation_fv_rs_prot_by = length(var.cloud_service_epg.relation_to_taboo_contracts) > 0 ? (
    var.cloud_service_epg.relation_to_taboo_contracts
  ) : null
  relation_fv_rs_prov_def = length(var.cloud_service_epg.relation_to_contract_epg_containers) > 0 ? (
    var.cloud_service_epg.relation_to_contract_epg_containers
  ) : null
  relation_fv_rs_sec_inherited = length(var.cloud_service_epg.relation_to_security_inherited_epgs) > 0 ? (
    var.cloud_service_epg.relation_to_security_inherited_epgs
  ) : null

  # Contract relations are genuine SDKv2 nested blocks (set-nested), not typed
  # attributes — rendered with `dynamic`, one block per list entry.
  dynamic "relation_fv_rs_cons" {
    for_each = { for c in var.cloud_service_epg.consumed_contracts : c.contract_dn => c }
    content {
      target_dn = relation_fv_rs_cons.value.contract_dn
      prio      = relation_fv_rs_cons.value.prio
    }
  }

  dynamic "relation_fv_rs_cons_if" {
    for_each = { for c in var.cloud_service_epg.consumed_contract_interfaces : c.contract_interface_dn => c }
    content {
      target_dn = relation_fv_rs_cons_if.value.contract_interface_dn
      prio      = relation_fv_rs_cons_if.value.prio
    }
  }

  dynamic "relation_fv_rs_prov" {
    for_each = { for c in var.cloud_service_epg.provided_contracts : c.contract_dn => c }
    content {
      target_dn            = relation_fv_rs_prov.value.contract_dn
      prio                 = relation_fv_rs_prov.value.prio
      label_match_criteria = relation_fv_rs_prov.value.label_match_criteria
    }
  }
}
