# Custom enterprise IaC guardrails (standalone file for clean upstream rebases)

variable "invoker_members" {
  type        = set(string)
  description = "IAM principals granted roles/run.invoker on the private backend (e.g., group:kesko-creative-studio-users@kesko.fi)."
  default     = ["user:rajesh@kvrajesh.altostrat.com"]
}

variable "allowed_orgs" {
  type        = string
  description = "Optional comma-separated Google Workspace domains enforced by backend auth guard (leave empty for Internal OAuth multi-domain orgs)."
  default     = ""
}

resource "google_cloud_run_v2_service_iam_member" "app_invokers" {
  for_each = var.invoker_members

  project  = var.project_id
  location = module.compute.service_location
  name     = module.compute.service_name
  role     = "roles/run.invoker"
  member   = each.value
}

# Regional Cloud Build staging bucket for Step 15 Izumi Agent deploy
# (Avoids gcloud builds submit auto-creating a default US <project>_cloudbuild bucket under EU-only org policies)
resource "google_storage_bucket" "cloudbuild_staging" {
  name                        = "${var.project_id}-cs-${var.environment}-cb-staging"
  location                    = var.region
  uniform_bucket_level_access = true
  force_destroy               = true

  lifecycle_rule {
    condition { age = 7 }
    action    { type = "Delete" }
  }
}
