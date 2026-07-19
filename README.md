# 💙 Cisco ACI **Cloud Service EPG** Terraform Module

> Manage a Cisco Cloud ACI **Cloud Service EPG** — a group of cloud-native or third-party service endpoints (class `cloudSvcEPg`, DN `uni/tn-{tenant}/cloudapp-{app}/cloudsvcepg-{name}`) under a Cloud Application Container — as a typed, secure-by-default building block targeting `CiscoDevNet/aci ~> 2.20`.

![Terraform](https://img.shields.io/badge/Terraform-%3E%3D1.3.0-7B42BC?logo=terraform&logoColor=white)
![Provider](https://img.shields.io/badge/CiscoDevNet%2Faci-~%3E%202.20-00BCEB?logo=cisco&logoColor=white)
![Module Version](https://img.shields.io/badge/module-v1.0.0-1F6FEB)
![Type](https://img.shields.io/badge/type-standalone-8957E5)
![Resources](https://img.shields.io/badge/resources-1-2E7D32)

## 🧩 Overview

This module manages a single Cloud Service EPG and every relationship the resource exposes as one coherent, secure-by-default unit:

- ☁️ **The Cloud Service EPG** (`aci_cloud_service_epg.this`) — a group of cloud-native or third-party service endpoints (an Azure SQL Server, Key Vault, Storage account, or a custom service) in the Cisco Cloud APIC policy model, addressed by the Distinguished Name `uni/tn-{tenant}/cloudapp-{app}/cloudsvcepg-{name}`.
- 🔌 **Connectivity and service-type posture** — `access_type` (public/private reachability), `deployment_type`, `cloud_service_epg_type` (the Azure service catalog or a custom type), `custom_service_type`, and `azure_private_endpoint` naming.
- 🛡️ **EPG-level enforcement posture** — `flood_on_encap`, `label_match_criteria`, `prio`, and `preferred_group_member` (kept out of the preferred/contract-bypass group by default).
- 🏷️ **The ACI metadata tail** — `annotation` (preserved as `orchestrator:terraform`), `name_alias`, and `description`.
- 🔗 **Every classic relation this resource exposes** — a typed VRF context, a custom QoS policy, graph containers, intra-EPG and taboo contracts, contract-EPG containers, security-inherited EPGs, and typed consumed/consumed-interface/provided contract relations.
- 🔑 **Scope, not credentials** — the EPG's only parent-referencing attribute is `cloud_application_container_dn` (there is no generic `parent_dn` on this resource); authentication and the APIC URL are the caller's provider concern and are never module variables.

> 💡 **Why it matters:** a Cloud Service EPG is how cloud-native and third-party services join the same contract-governed policy model as any other ACI endpoint group — get its connectivity posture, relations, and preferred-group membership right once, as a typed unit, and every consuming contract or security review inherits a consistent, auditable object.

## ❤️ Support this project

If these Terraform modules have been helpful to you or your organization, I'd appreciate your support
in any of the following ways:

- ⭐ **Star this repository** to help others discover this Terraform module.
- 🤝 **Connect with me on LinkedIn:** [linkedin.com/in/microsoftexpert](https://www.linkedin.com/in/microsoftexpert)
- ☕ **Buy me a coffee:** [buymeacoffee.com/microsoftexpert](https://buymeacoffee.com/microsoftexpert)

Whether it's a star, a professional connection, or a coffee, every gesture helps keep these modules
actively maintained and continually improving. Thank you for being part of the community!

## 🗺️ Where this fits in the family

```mermaid
graph LR
  apic["Cisco Cloud APIC fabric (provider auth, out of band)"]:::ext
  ten["terraform-aci-tenant"]:::sib
  cac["terraform-aci-cloud-application-container"]:::sib
  csepg["terraform-aci-cloud-service-epg (this module)"]:::this
  cls["aci_cloud_service_epg - class cloudSvcEPg - DN uni/tn-{tenant}/cloudapp-{app}/cloudsvcepg-{name}"]:::keystone
  vrf["terraform-aci-vrf"]:::sib
  ctr["terraform-aci-contract"]:::sib
  flt["terraform-aci-filter"]:::sib

  apic -->|"provider configured by caller"| csepg
  ten -->|"tenant_dn"| cac
  cac -->|"cloud_application_container_dn"| csepg
  csepg -->|"manages"| cls
  vrf -->|"VRF DN (relation_to_vrf)"| csepg
  ctr -->|"contract DN (consumed_contracts / provided_contracts)"| csepg
  flt -->|"filter DN (via contract subjects)"| ctr

  classDef this fill:#00BCEB,color:#fff,stroke:#00BCEB;
  classDef keystone fill:#0D274D,color:#fff,stroke:#0D274D;
  classDef sib fill:#f5f5f5,color:#333,stroke:#cccccc;
  classDef ext fill:#eeeeff,color:#333,stroke:#9999ff;
```

The Cloud Service EPG sits under a Cloud Application Container (itself under a tenant). It takes exactly one parent DN — `cloud_application_container_dn` — and consumes a VRF and contracts by DN from their own modules; it emits an `id` (its DN) that downstream contract relations authored from the other side can reference.

## 🧬 What this module builds

```mermaid
graph TD
  n["cloud_service_epg.name (required, immutable)"]:::in
  posture["access_type / deployment_type / cloud_service_epg_type / custom_service_type / azure_private_endpoint"]:::in
  enf["flood_on_encap / label_match_criteria / preferred_group_member / prio"]:::in
  meta["annotation / name_alias / description"]:::in
  rel1["relation_to_vrf / relation_to_custom_qos_policy"]:::in
  rel2["relation_to_graph_containers / _intra_epg_contracts / _taboo_contracts / _contract_epg_containers / _security_inherited_epgs"]:::in
  rel3["consumed_contracts / consumed_contract_interfaces / provided_contracts"]:::in
  this["aci_cloud_service_epg.this (keystone, cloudSvcEPg)"]:::this
  oid["output: id (DN)"]:::out
  onm["output: name"]:::out
  oat["output: access_type"]:::out
  oct["output: cloud_service_epg_type"]:::out

  n --> this
  posture --> this
  enf --> this
  meta --> this
  rel1 --> this
  rel2 --> this
  rel3 --> this
  this --> oid
  this --> onm
  this --> oat
  this --> oct

  classDef this fill:#00BCEB,color:#fff,stroke:#00BCEB;
  classDef in fill:#f5f5f5,color:#333,stroke:#cccccc;
  classDef out fill:#eeeeff,color:#333,stroke:#9999ff;
```

**Resource inventory**

| Resource | Name | Cardinality | Role |
|---|---|---|---|
| `aci_cloud_service_epg` | `this` | 1 (keystone) | The Cloud Service EPG (`cloudSvcEPg`), including its posture, metadata tail, and every classic relation the resource exposes. |

## ✅ Provider / Versions

| Requirement | Value |
|---|---|
| Terraform | `>= 1.3.0` (uses `optional()` object defaults) |
| Provider | `CiscoDevNet/aci ~> 2.20` |
| Provider block | **None in this module** — the caller configures and authenticates the provider (username/password, X.509 signature, or login domain) out of band. |
| Scope | `cloud_application_container_dn` — the Cloud Application Container this EPG lives under. |

**Schema notes that bite** (verified against the live provider schema):

- 🔒 **`cloud_service_epg.name` is immutable.** Changing it forces replacement of the EPG. Treat renames as migrations.
- ℹ️ **This is a classic (SDKv2) resource, not a migrated one.** There is no generic `parent_dn` and no deprecated `tenant_dn` attribute — the real, current parent attribute is `cloud_application_container_dn`, and this module wires it directly.
- ⚠️ **Contract relations are genuine SDKv2 nested blocks, not typed attributes.** `relation_fv_rs_cons`, `relation_fv_rs_cons_if`, and `relation_fv_rs_prov` must be rendered with HCL `dynamic` blocks — assigning them with `=` fails validation ("Unsupported argument ... did you mean to define a block"). This module renders them correctly from the typed `consumed_contracts` / `consumed_contract_interfaces` / `provided_contracts` list inputs.
- ℹ️ **Other relations are flat single- or multi-value attributes**, not blocks: `relation_cloud_rs_cloud_epg_ctx` (VRF, single DN string), `relation_fv_rs_cust_qos_pol` (single DN string), and the DN-set attributes `relation_fv_rs_graph_def` / `relation_fv_rs_intra_epg` / `relation_fv_rs_prot_by` / `relation_fv_rs_prov_def` / `relation_fv_rs_sec_inherited`.
- ⚠️ **Cloud APIC only.** `aci_cloud_service_epg` applies to a Cisco Cloud APIC fabric, not an on-premises APIC.
- ℹ️ **`preferred_group_member` defaults to `exclude`** in both the provider and this module — the EPG never bypasses contract enforcement unless explicitly opted in.
- ℹ️ **`id` is the DN** (`uni/tn-{tenant}/cloudapp-{app}/cloudsvcepg-{name}`), computed by APIC at create.
- ⚠️ **`validate_relation_dn` (provider default `true`)** fails apply if any relation input (VRF, QoS policy, contract, contract interface, taboo contract, graph container, security-inherited EPG) points at an object that does not exist.

## 🔑 Required APIC Roles & Privileges

Scope the caller's APIC login to the least privilege this module needs:

- Role `cloud-tenant-admin` (or a custom role with **cloud tenant networking / EPG** write privilege) scoped to the tenant's security domain, to create or modify the Cloud Service EPG.
- **Read** on the VRF, custom QoS policy, contracts, contract interfaces, taboo contracts, graph containers, and any security-inherited EPG referenced by the relation inputs.

The module never sees a credential — authentication is a provider/caller concern supplied out of band (e.g. `ACI_USERNAME` / `ACI_PASSWORD`, or `ACI_PRIVATE_KEY` / `ACI_CERT_NAME` for signature-based auth).

## Cisco ACI Prerequisites

- A reachable **Cisco Cloud APIC** fabric whose version is compatible with the `~> 2.20` provider, with the provider configured and authenticated by the caller.
- In production, the provider should be configured with `insecure = false` and proper CA trust — the provider's own default (`insecure = true`, skip TLS verification) is not a safe steady state.
- The parent Cloud Application Container exists (or is created in the same configuration).
- Any VRF, custom QoS policy, contract, contract interface, taboo contract, graph container, or security-inherited EPG referenced by a relation input exists so the provider's DN validation passes.

## 📁 Module Structure

```
terraform-aci-cloud-service-epg/
├── providers.tf     # terraform{} + required_providers (aci ~> 2.20); no provider block
├── variables.tf     # the Cloud Service EPG object — deeply typed, secure defaults, heredoc schema, validations
├── main.tf          # aci_cloud_service_epg.this (keystone) + posture + metadata tail + typed classic relations
├── outputs.tf       # id (the DN) first, then name / access_type / cloud_service_epg_type
├── README.md        # this document
├── SCOPE.md         # cross-module contract (scope, consumes/emits, roles, prerequisites)
├── LICENSE          # MIT
└── .gitignore       # canonical library ignore set
```

## ⚙️ Quick Start

```hcl
# The caller configures the provider (authentication is out of band).
provider "aci" {
  # username / password, or private_key + cert_name for signature auth;
  # url = "https://apic.example.com"; set insecure = false in production.
}

module "sql_service_epg" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-cloud-service-epg.git?ref=v1.0.0"

  cloud_application_container_dn = "uni/tn-core-prod/cloudapp-payments"

  cloud_service_epg = {
    name                   = "sql-service"
    cloud_service_epg_type = "Azure-SqlServer"
    access_type            = "Public"
    deployment_type        = "CloudNative"
    relation_to_vrf        = { vrf_dn = "uni/tn-core-prod/ctx-core-vrf" }
  }
}

output "cloud_service_epg_dn" {
  value = module.sql_service_epg.id # pass this to contract relations authored from the other side
}
```

## 🔌 Cross-Module Contract

**Consumes**

| Input | Type | Typical source |
|---|---|---|
| `cloud_application_container_dn` | string (DN) | terraform-aci-cloud-application-container |
| `cloud_service_epg` | `object({...})` | caller (name + posture + metadata + typed classic relations) |

**Emits**

| Output | Description | Consumed by |
|---|---|---|
| `id` | Cloud Service EPG DN (`uni/tn-{tenant}/cloudapp-{app}/cloudsvcepg-{name}`) — primary reference | contract relations authored from the other side, downstream policy |
| `name` | Cloud Service EPG name | composition / audit |
| `access_type` | Effective connectivity type | audits / composition |
| `cloud_service_epg_type` | Effective cloud service type | audits / composition |

## 📚 Example Library

<details><summary><strong>1 · Minimal — a Cloud Service EPG with secure defaults</strong></summary>

```hcl
module "service_epg" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-cloud-service-epg.git?ref=v1.0.0"

  cloud_application_container_dn = "uni/tn-core-prod/cloudapp-payments"

  cloud_service_epg = {
    name = "generic-service"
  }
}
```

> 💡 The minimal call creates only the EPG. `annotation` is preserved as `orchestrator:terraform`, `preferred_group_member` stays `exclude` (no contract bypass), and no relations are set.
</details>

<details><summary><strong>2 · An Azure SQL Server service EPG</strong></summary>

```hcl
module "sql_epg" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-cloud-service-epg.git?ref=v1.0.0"

  cloud_application_container_dn = "uni/tn-core-prod/cloudapp-payments"

  cloud_service_epg = {
    name                   = "sql-service"
    cloud_service_epg_type = "Azure-SqlServer"
    access_type             = "Public"
    deployment_type         = "CloudNative"
  }
}
```

> ℹ️ `cloud_service_epg_type` selects the Azure service catalog entry; leave it `"Unknown"` (the default) for generic or not-yet-cataloged services.
</details>

<details><summary><strong>3 · Binding the EPG to a VRF context</strong></summary>

```hcl
module "sql_epg" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-cloud-service-epg.git?ref=v1.0.0"

  cloud_application_container_dn = "uni/tn-core-prod/cloudapp-payments"

  cloud_service_epg = {
    name            = "sql-service"
    relation_to_vrf = { vrf_dn = "uni/tn-core-prod/ctx-core-vrf" }
  }
}
```

> ⚠️ The referenced VRF must exist (or be created in the same apply). With the provider's `validate_relation_dn` default of `true`, a dangling relation fails at apply — fix the missing VRF rather than disabling validation.
</details>

<details><summary><strong>4 · Consuming and providing contracts</strong></summary>

```hcl
module "sql_epg" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-cloud-service-epg.git?ref=v1.0.0"

  cloud_application_container_dn = "uni/tn-core-prod/cloudapp-payments"

  cloud_service_epg = {
    name = "sql-service"

    provided_contracts = [
      { contract_dn = "uni/tn-core-prod/brc-app-to-sql" }
    ]
    consumed_contracts = [
      { contract_dn = "uni/tn-core-prod/brc-sql-to-backup", prio = "level3" }
    ]
  }
}
```

> ℹ️ `provided_contracts` / `consumed_contracts` render as genuine SDKv2 `dynamic` blocks (`relation_fv_rs_prov` / `relation_fv_rs_cons`) under the hood — the module hides that shape behind a typed list.
</details>

<details><summary><strong>5 · A consumed contract interface</strong></summary>

```hcl
module "sql_epg" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-cloud-service-epg.git?ref=v1.0.0"

  cloud_application_container_dn = "uni/tn-core-prod/cloudapp-payments"

  cloud_service_epg = {
    name = "sql-service"

    consumed_contract_interfaces = [
      { contract_interface_dn = "uni/tn-common/cif-shared-dns" }
    ]
  }
}
```

</details>

<details><summary><strong>6 · A custom service type</strong></summary>

```hcl
module "custom_epg" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-cloud-service-epg.git?ref=v1.0.0"

  cloud_application_container_dn = "uni/tn-core-prod/cloudapp-integrations"

  cloud_service_epg = {
    name                   = "partner-api"
    cloud_service_epg_type = "Custom"
    custom_service_type    = "partner-rest-api"
    access_type            = "PublicAndPrivate"
  }
}
```

> ℹ️ Set `custom_service_type` only when `cloud_service_epg_type = "Custom"` — it carries the caller's own service-tag label.
</details>

<details><summary><strong>7 · A taboo contract relation</strong></summary>

```hcl
module "sql_epg" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-cloud-service-epg.git?ref=v1.0.0"

  cloud_application_container_dn = "uni/tn-core-prod/cloudapp-payments"

  cloud_service_epg = {
    name = "sql-service"

    relation_to_taboo_contracts = [
      "uni/tn-core-prod/taboo-deny-internet"
    ]
  }
}
```

> 🔒 Taboo contracts deny explicit traffic regardless of other contracts — use them to encode a hard security boundary this EPG must never cross.
</details>

<details><summary><strong>8 · Security inheritance from another EPG</strong></summary>

```hcl
module "sql_epg" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-cloud-service-epg.git?ref=v1.0.0"

  cloud_application_container_dn = "uni/tn-core-prod/cloudapp-payments"

  cloud_service_epg = {
    name = "sql-service"

    relation_to_security_inherited_epgs = [
      "uni/tn-core-prod/ap-payments/epg-app-tier"
    ]
  }
}
```

> ℹ️ Inheriting security config from another EPG (`relation_fv_rs_sec_inherited`) lets this EPG reuse an existing contract posture instead of re-declaring it.
</details>

<details><summary><strong>9 · A custom QoS policy relation</strong></summary>

```hcl
module "sql_epg" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-cloud-service-epg.git?ref=v1.0.0"

  cloud_application_container_dn = "uni/tn-core-prod/cloudapp-payments"

  cloud_service_epg = {
    name = "sql-service"
    relation_to_custom_qos_policy = {
      qos_custom_policy_dn = "uni/tn-core-prod/qoscustom-gold"
    }
  }
}
```

</details>

<details><summary><strong>10 · Intra-EPG contract (deny-all-within-EPG posture)</strong></summary>

```hcl
module "sql_epg" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-cloud-service-epg.git?ref=v1.0.0"

  cloud_application_container_dn = "uni/tn-core-prod/cloudapp-payments"

  cloud_service_epg = {
    name = "sql-service"

    relation_to_intra_epg_contracts = [
      "uni/tn-core-prod/brc-intra-sql"
    ]
  }
}
```

> ⚠️ Setting `relation_to_intra_epg_contracts` moves the EPG from "allow all within EPG" to "deny all within EPG" — only traffic matching the referenced contract is permitted between endpoints in this EPG. Confirm this is intended before applying.
</details>

<details><summary><strong>11 · Opting into the preferred group (documentation variant)</strong></summary>

```hcl
module "sql_epg" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-cloud-service-epg.git?ref=v1.0.0"

  cloud_application_container_dn = "uni/tn-core-prod/cloudapp-payments"

  cloud_service_epg = {
    name                   = "sql-service"
    preferred_group_member = "include" # bypasses contract enforcement for preferred-group traffic
  }
}
```

> 🔒 This suite defaults `preferred_group_member` to `exclude`. Only set `include` when the EPG is deliberately meant to bypass contract enforcement within the preferred group — document the exception.
</details>

<details><summary><strong>12 · Metadata: alias, description, and an Azure Private Endpoint naming override</strong></summary>

```hcl
module "sql_epg" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-cloud-service-epg.git?ref=v1.0.0"

  cloud_application_container_dn = "uni/tn-core-prod/cloudapp-payments"

  cloud_service_epg = {
    name                   = "sql-service"
    name_alias             = "Payments SQL"
    description            = "Azure SQL Server backing the payments application"
    azure_private_endpoint = "pe-{{applicationName}}-{{name}}"
  }
}
```

</details>

<details><summary><strong>13 · Least-privilege operating model (documentation variant)</strong></summary>

```hcl
# Configure the provider with a login scoped to cloud-tenant networking only —
# not a fabric-wide admin — for day-2 changes to an existing EPG.
provider "aci" {
  # username    = "svc-cloud-tenant-admin" # a cloud-tenant-admin role, write-scoped
  #                                         # to this tenant's security domain
  # private_key = var.apic_private_key      # signature auth avoids login-rate limits
  # cert_name   = "terraform-cert"
  # url         = "https://apic.example.com"
  # insecure    = false
}

module "sql_epg" {
  source                          = "git::https://github.com/microsoftexpert/terraform-aci-cloud-service-epg.git?ref=v1.0.0"
  cloud_application_container_dn = "uni/tn-core-prod/cloudapp-payments"
  cloud_service_epg               = { name = "sql-service" }
}
```

> 🔒 Delegate day-2 EPG management to a `cloud-tenant-admin` role scoped to the tenant's security domain. Prefer signature-based (X.509) auth for automation to avoid APIC login-rate thresholds.
</details>

<details><summary><strong>14 · Many service EPGs from one definition (caller-side for_each)</strong></summary>

```hcl
locals {
  service_epgs = {
    "sql"     = { name = "sql-service", cloud_service_epg_type = "Azure-SqlServer" }
    "storage" = { name = "storage-service", cloud_service_epg_type = "Azure-Storage" }
    "keyvault" = { name = "keyvault-service", cloud_service_epg_type = "Azure-KeyVault" }
  }
}

module "service_epgs" {
  source   = "git::https://github.com/microsoftexpert/terraform-aci-cloud-service-epg.git?ref=v1.0.0"
  for_each = local.service_epgs

  cloud_application_container_dn = "uni/tn-core-prod/cloudapp-payments"
  cloud_service_epg               = each.value
}

output "service_epg_dns" {
  value = { for k, m in module.service_epgs : k => m.id }
}
```

> 💡 Instantiate the module with `for_each` to manage a fleet of Cloud Service EPGs from a single, auditable map.
</details>

<details><summary><strong>15 · 🏗️ End-to-end composition — tenant → cloud application container → cloud service EPG → contract</strong></summary>

```hcl
provider "aci" {
  # configured + authenticated by the caller; insecure = false in production
}

# 1) The keystone tenant — the root everything nests under.
module "tenant" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-tenant.git?ref=v1.0.0"
  tenant = { name = "core-prod", description = "Core production tenant" }
}

# 2) A VRF in the tenant, referenced by the EPG's VRF relation.
module "vrf" {
  source    = "git::https://github.com/microsoftexpert/terraform-aci-vrf.git?ref=v1.0.0"
  tenant_dn = module.tenant.id
  vrf       = { name = "core-vrf" }
}

# 3) A Cloud Application Container in the tenant.
module "cloud_app_container" {
  source    = "git::https://github.com/microsoftexpert/terraform-aci-cloud-application-container.git?ref=v1.0.0"
  tenant_dn = module.tenant.id
  cloud_application_container = { name = "payments" }
}

# 4) A contract in the same tenant.
module "contract" {
  source    = "git::https://github.com/microsoftexpert/terraform-aci-contract.git?ref=v1.0.0"
  tenant_dn = module.tenant.id
  contract  = { name = "app-to-sql" }
}

# 5) The Cloud Service EPG — the keystone this module builds.
module "sql_epg" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-cloud-service-epg.git?ref=v1.0.0"

  cloud_application_container_dn = module.cloud_app_container.id

  cloud_service_epg = {
    name                   = "sql-service"
    cloud_service_epg_type = "Azure-SqlServer"
    relation_to_vrf        = { vrf_dn = module.vrf.id }
    provided_contracts     = [{ contract_dn = module.contract.id }]
  }
}

output "cloud_service_epg_dn" { value = module.sql_epg.id }
```

> 🏗️ One tenant in; a fully-scoped cloud service policy out. `module.cloud_app_container.id` becomes this module's `cloud_application_container_dn`, and `module.vrf.id` / `module.contract.id` wire in by DN through the typed relation inputs — the same DN-composition pattern every module in this suite follows.
</details>

## 📥 Inputs

| Name | Type | Required | Default | Description |
|---|---|:--:|---|---|
| `cloud_application_container_dn` | `string` (DN) | ✅ | — | Parent Cloud Application Container DN (`uni/tn-{tenant}/cloudapp-{app}`). |
| `cloud_service_epg` | `object({...})` | ✅ | — | The EPG: `name` (required, immutable) plus posture, metadata tail, and typed classic relations. |

<details><summary><strong>Full input schema (from <code>variables.tf</code>)</strong></summary>

```hcl
variable "cloud_application_container_dn" {
  type = string
  # validation: must match ^uni/tn-[^/]+/cloudapp-[^/]+$
}

variable "cloud_service_epg" {
  type = object({
    name                   = string                                    # REQUIRED, immutable (force-new), 1-64 chars
    access_type            = optional(string, "Public")                # Private | Public | PublicAndPrivate | Unknown
    deployment_type        = optional(string, "Unknown")                # CloudNative | CloudNativeManaged | Third-party | Third-partyManaged | Unknown
    flood_on_encap         = optional(string, "disabled")                # disabled | enabled
    label_match_criteria   = optional(string, "AtleastOne")             # All | AtleastOne | AtmostOne | None
    preferred_group_member = optional(string, "exclude")                # exclude | include
    prio                   = optional(string, "unspecified")            # level1-level6 | unspecified
    cloud_service_epg_type = optional(string, "Unknown")                # Azure-* types | Custom | Unknown
    custom_service_type    = optional(string, null)
    azure_private_endpoint = optional(string, null)
    annotation             = optional(string, "orchestrator:terraform")
    name_alias             = optional(string, null)
    description            = optional(string, null)

    relation_to_vrf                = optional(object({ vrf_dn = string }), null)
    relation_to_custom_qos_policy  = optional(object({ qos_custom_policy_dn = string }), null)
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
  # validation: name is 1-64 chars, matches ^[a-zA-Z0-9_.:-]+$, and every enum
  # is checked against the live provider's allowed values.
}
```

</details>

## 🧾 Outputs

| Output | Description | Notes |
|---|---|---|
| `id` | Cloud Service EPG Distinguished Name (`uni/tn-{tenant}/cloudapp-{app}/cloudsvcepg-{name}`) | Primary cross-module reference. |
| `name` | Cloud Service EPG name | For composition / audit. |
| `access_type` | Effective connectivity type | Reflects the applied value. |
| `cloud_service_epg_type` | Effective cloud service type | Reflects the applied value. |

## 🧠 Architecture Notes

- **One keystone, no children.** `aci_cloud_service_epg.this` is the single resource. Every relationship this resource exposes is a flat attribute or nested block on the EPG itself, so there is nothing left to model as a separate child resource — a fully coherent single-keystone module.
- **Classic (SDKv2) shape, not migrated.** There is no generic `parent_dn` or deprecated `tenant_dn` — the real parent attribute is `cloud_application_container_dn`, wired directly. Relations are flat `relation_*` attributes and, for the contract relations, genuine SDKv2 nested blocks.
- **`dynamic` blocks for true nested-block relations.** `relation_fv_rs_cons`, `relation_fv_rs_cons_if`, and `relation_fv_rs_prov` are SDKv2 blocks, not attributes — the module renders them with `dynamic "relation_fv_rs_cons" { ... }` from the typed `consumed_contracts` / `consumed_contract_interfaces` / `provided_contracts` list inputs, keyed by the target DN so entries address stably.
- **Unmanaged when empty.** Single- and multi-value relation attributes are passed `null` (not an empty value) when the caller supplies nothing, so the module never fights provider-computed state or produces a spurious diff.
- **Immutable identity.** `cloud_service_epg.name` is force-new: a rename destroys and recreates the EPG. The `validation` blocks reject names and enum values that violate the ACI/provider rules at plan time, not apply time.
- **Secure by omission.** The minimal call preserves the `orchestrator:terraform` annotation, keeps `preferred_group_member` at `exclude`, and sets no relations — nothing permissive is created by default.

## 🧱 Design Principles

| Concern | Secure default | How to opt out (deliberately) |
|---|---|---|
| `cloud_service_epg.preferred_group_member` | `exclude` — the EPG never bypasses contract enforcement via the preferred group | Set `"include"` deliberately, and document why. |
| `cloud_service_epg.annotation` | `orchestrator:terraform` — Terraform-managed objects stay identifiable in APIC | Extend the marker; do not blank it. |
| `cloud_service_epg.flood_on_encap` | `disabled` — no EPG-level L2 multicast/broadcast/link-local flooding beyond BD settings | Set `"enabled"` explicitly if the workload requires it. |
| Relation inputs | `null` / `[]` — no relation forced by default | Populate the relevant `relation_to_*` / `consumed_contracts` / `provided_contracts` input. |
| Transport (provider) | This suite instructs callers to set `insecure = false` with CA trust | The provider default is `insecure = true`; do not keep it as a steady state. |
| Secrets | None accepted or emitted | n/a — the EPG carries no secret material; credentials are provider config. |

## 🚀 Runbook

```bash
# From the module directory (offline, no credentials, no backend):
terraform init -backend=false
terraform validate
terraform fmt -check
```

- Pin the module by immutable tag: `?ref=v1.0.0` — never a branch.
- This module is plan-only from the library's perspective. A human runs `terraform plan` / `apply` against a sub-production Cloud APIC from their own pipeline, with a login scoped to the permissions above. No cloud apply happens here.

## 🧪 Testing

The offline proof gate for this module:

- ✅ `terraform validate` — parses the module, resolves the `cloud_service_epg` object type, runs the name and enum validations, confirms every argument exists in the provider schema, and confirms the contract relations are correctly expressed as `dynamic` blocks (not `=` assignments).
- ✅ `terraform fmt -check` — canonical formatting.
- ⛔ **Not exercised offline** (only a real `plan` / `apply` against a Cloud APIC covers these): DN validation of every relation input (server-side `validate_relation_dn`), APIC-side name-collision checks, and the computed DN returned as `id`.

## 💬 Example Output

```text
$ terraform output
access_type            = "Public"
cloud_service_epg_type = "Azure-SqlServer"
id                      = "uni/tn-core-prod/cloudapp-payments/cloudsvcepg-sql-service"
name                    = "sql-service"
```

## 🔍 Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| `cloud_service_epg.name must be 1-64 characters` | Name is empty or too long | Use a 1-64 character name. |
| `cloud_service_epg.name may contain only letters, digits, and the characters _ . : -` | Name has spaces or unsupported characters | Remove spaces/special characters (ACI naming rules). |
| `cloud_application_container_dn must be a Cloud Application Container DN ...` | Value isn't a `uni/tn-{tenant}/cloudapp-{app}` DN | Pass the parent Cloud Application Container module's `id` output. |
| `... must be one of: ...` for any posture field | Value outside the live provider's allowed enum | Use one of the listed values (see the Inputs schema). |
| `Unsupported argument ... did you mean to define a block` | Attempting to assign a contract relation with `=` instead of a block | Not reproducible through this module's inputs — if hand-editing `main.tf`, use `dynamic` for `relation_fv_rs_cons` / `_cons_if` / `_prov`. |
| Changing `name` wants to destroy/recreate the EPG | `cloud_service_epg.name` is immutable (force-new) | Treat a rename as a migration; expect the EPG to be replaced. |
| Apply fails validating a relation (VRF, contract, QoS policy, …) | The referenced object does not exist | Create the referenced object first (or in the same apply); do not disable `validate_relation_dn`. |
| `Post ... 401` / authentication error | Provider not configured or wrong credentials | Configure the `aci` provider with valid credentials and `url`; prefer signature auth for automation. |
| TLS verification error against the APIC | `insecure = false` (correct) but no CA trust | Install the Cloud APIC's CA chain in the caller's trust store rather than reverting to `insecure = true`. |

## 🔗 Related Docs

- Cisco ACI provider — [`aci_cloud_service_epg`](https://registry.terraform.io/providers/CiscoDevNet/aci/latest/docs/resources/cloud_service_epg)
- Cisco ACI provider — [provider configuration & authentication](https://registry.terraform.io/providers/CiscoDevNet/aci/latest/docs)
- Cisco APIC object model — class `cloudSvcEPg` (the Cloud Service EPG).
- Sibling modules: `terraform-aci-tenant`, `terraform-aci-cloud-application-container`, `terraform-aci-vrf`, `terraform-aci-contract`, `terraform-aci-filter`.
- This module's `SCOPE.md` — the cross-module contract.

---

> 💙 *"Infrastructure as Code should be standardized, consistent, and secure."*
