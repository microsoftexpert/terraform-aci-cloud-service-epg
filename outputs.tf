output "id" {
  description = <<-EOT
    Distinguished Name (DN) of the Cloud Service EPG —
    uni/tn-{tenant}/cloudapp-{app}/cloudsvcepg-{name}. This is the primary
    cross-module reference for anything that binds to this EPG downstream (e.g. a
    contract relation authored from the other side).
  EOT
  value       = aci_cloud_service_epg.this.id
}

output "name" {
  description = "The Cloud Service EPG name (cloudSvcEPg.name)."
  value       = aci_cloud_service_epg.this.name
}

output "access_type" {
  description = "The effective connectivity type (cloudSvcEPg.accessType) — Private, Public, PublicAndPrivate, or Unknown."
  value       = aci_cloud_service_epg.this.access_type
}

output "cloud_service_epg_type" {
  description = "The effective cloud service type (cloudSvcEPg.cloudSvcEPgType)."
  value       = aci_cloud_service_epg.this.cloud_service_epg_type
}
