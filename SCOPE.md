# SCOPE.md — terraform-aci-cloud-service-epg

## Design intent

This module manages a single Cisco ACI **Cloud Service EPG** (`aci_cloud_service_epg`, class `cloudSvcEPg`,
DN `uni/tn-{tenant}/cloudapp-{app}/cloudsvcepg-{name}`) — a Cloud APIC construct that groups cloud-native
or third-party service endpoints (an Azure SQL Server, Key Vault, Storage account, or a custom service) so
they can be reached and governed through the same contract model as any other endpoint group. Every
relationship this resource exposes (VRF context, custom QoS policy, contract consumption/provision, taboo
contracts, security inheritance) is a flat classic-provider attribute on the EPG itself, so the whole
object is naturally a single keystone with no separate child resources to own.

## In scope

- `aci_cloud_service_epg.this` — the Cloud Service EPG (single keystone). Includes the connectivity and
  service-type posture (`access_type`, `deployment_type`, `cloud_service_epg_type`, `custom_service_type`,
  `azure_private_endpoint`), the EPG-level flooding and QoS posture (`flood_on_encap`, `prio`), the
  preferred-group posture (`preferred_group_member`), the metadata tail (`annotation`, `name_alias`,
  `description`), and every classic relation the resource exposes: the VRF context
  (`relation_cloud_rs_cloud_epg_ctx`), custom QoS policy (`relation_fv_rs_cust_qos_pol`), graph containers,
  intra-EPG contract, taboo contracts, contract-EPG containers, security-inherited EPGs, and the
  contract consume/consume-interface/provide relations.

## Out of scope / consumed by DN

- The parent Cloud Application Container (`cloud_application_container_dn`) — owned by its own module and
  consumed as this EPG's parent DN.
- The VRF, custom QoS policy, contracts, contract interfaces, taboo contracts, graph containers, and any
  security-inherited EPG referenced by the relation inputs — each owned by its own module and consumed
  **by DN**.

## Consumes

| Input | Type | Source module |
|---|---|---|
| `cloud_application_container_dn` | string (DN) | terraform-aci-cloud-application-container |
| `cloud_service_epg` | `object({...})` | caller (name + posture + metadata + classic relation inputs) |

Referenced-by-DN inputs nested in `cloud_service_epg` (VRF, custom QoS policy, contracts, contract
interfaces, taboo contracts, graph containers, security-inherited EPGs) are typically sourced from
`terraform-aci-vrf`, a QoS custom-policy module, `terraform-aci-contract`, and sibling EPG modules respectively.

## 🔑 Required APIC Roles & Privileges

- Role `cloud-tenant-admin` (or a custom role with **cloud tenant networking / EPG** write privilege)
  scoped to the tenant's security domain, to create or modify the Cloud Service EPG.
- **Read** on the VRF, custom QoS policy, contracts, contract interfaces, taboo contracts, graph containers,
  and any security-inherited EPG referenced by the relation inputs.

## Cisco ACI Prerequisites

- A **Cloud APIC** fabric reachable at the configured URL (this resource is not supported on on-premises
  APIC), with the provider configured and authenticated by the caller (never in this module); in
  production, `insecure = false` with proper CA trust.
- The parent Cloud Application Container exists (or is created in the same apply).
- Any VRF, custom QoS policy, contract, contract interface, taboo contract, graph container, or
  security-inherited EPG referenced by a relation input exists so the provider's DN validation passes.

## Emits

| Output | Description | Consumed by |
|---|---|---|
| `id` | Cloud Service EPG DN (`uni/tn-{tenant}/cloudapp-{app}/cloudsvcepg-{name}`) | contract relations authored from the other side, downstream policy |
| `name` | Cloud Service EPG name | composition / audit |
| `access_type` | Effective connectivity type | audits / composition |
| `cloud_service_epg_type` | Effective cloud service type | audits / composition |

## Provider gotchas

- `name` is immutable (force-new) — a rename replaces the EPG.
- `aci_cloud_service_epg` is a **classic (SDKv2)** resource: there is no generic `parent_dn` or deprecated
  `tenant_dn` attribute here — the real, current parent attribute is `cloud_application_container_dn`, and
  this module wires it directly.
- Single-value relations (`relation_cloud_rs_cloud_epg_ctx`, `relation_fv_rs_cust_qos_pol`) and multi-value
  DN-set relations (`relation_fv_rs_graph_def`, `relation_fv_rs_intra_epg`, `relation_fv_rs_prot_by`,
  `relation_fv_rs_prov_def`, `relation_fv_rs_sec_inherited`) are flat provider attributes assigned with
  `=`. The contract relations (`relation_fv_rs_cons`, `relation_fv_rs_cons_if`, `relation_fv_rs_prov`) are
  genuine **SDKv2 nested blocks** and must be rendered with `dynamic` blocks, not `=` assignment — the
  provider rejects the latter with "Unsupported argument ... did you mean to define a block".
- `preferred_group_member` defaults to `exclude` both in the provider and in this module — the EPG is kept
  out of preferred-group (contract-bypass) membership unless explicitly opted in.
- `validate_relation_dn` (provider default `true`) fails apply if a referenced VRF, contract, QoS policy, or
  other relation target DN does not exist — fix the missing object rather than disabling validation.
- This resource is supported on **Cloud APIC only**; it does not apply to an on-premises APIC fabric.

## Design decisions

- Per this module suite's standalone-keystone convention, the single resource is `aci_cloud_service_epg.this`
  and the EPG `id` (its DN) is emitted first for cross-module wiring.
- Per this suite's type-is-the-contract convention, every classic flat/set relation is modeled as a typed
  `relation_to_*` object or a typed list of objects on the `cloud_service_epg` input, and rendered to the
  provider's real attribute/block shape in `main.tf` — callers never hand-assemble the provider's raw
  attribute names.
- Per this suite's secure-by-default convention, the minimal call leaves `preferred_group_member` at
  `exclude` (no contract bypass), sets no relations, and preserves the `orchestrator:terraform` annotation.
- Per this suite's scope convention, the module takes exactly the parent DN the live schema exposes
  (`cloud_application_container_dn`) and no provider configuration — authentication is the caller's concern.
