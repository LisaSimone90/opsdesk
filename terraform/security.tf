# 1. Dedicated runtime identity for opsdesk-api (starts with 0 permissions)
resource "google_service_account" "opsdesk_runtime" {
  account_id   = "opsdesk-api-runtime"
  display_name = "OpsDesk API Cloud Run Runtime SA"
}

# 2. The empty secret container in Secret Manager
resource "google_secret_manager_secret" "opsdesk_api_key" {
  secret_id = "opsdesk-api-key"

  replication {
    auto {}
  }
}

# 3. Least-privilege IAM: grant access ONLY to this specific secret
resource "google_secret_manager_secret_iam_member" "runtime_secret_access" {
  secret_id = google_secret_manager_secret.opsdesk_api_key.id
  role      = "roles/secretmanager.secretAccessor"
  member    = "serviceAccount:${google_service_account.opsdesk_runtime.email}"
}