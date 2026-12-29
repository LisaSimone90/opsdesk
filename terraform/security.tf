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

resource "google_service_account_iam_member" "deployer_act_as_runtime" {
  service_account_id = google_service_account.opsdesk_runtime.name
  role               = "roles/iam.serviceAccountUser"
  member             = "serviceAccount:gh-actions-deployer@${var.project_id}.iam.gserviceaccount.com"
}

# 4. Auto-generate a strong DB password (never hardcoded in Terraform)
resource "random_password" "db_password" {
  length  = 24
  special = true
}

# 5. Secret Manager container + version for DB password
resource "google_secret_manager_secret" "opsdesk_db_password" {
  secret_id = "opsdesk-db-password"

  replication {
    auto {}
  }
}

resource "google_secret_manager_secret_version" "opsdesk_db_password_v1" {
  secret      = google_secret_manager_secret.opsdesk_db_password.id
  secret_data = random_password.db_password.result
}

# 6. Secret Manager container + version for DB private host
resource "google_secret_manager_secret" "opsdesk_db_host" {
  secret_id = "opsdesk-db-host"

  replication {
    auto {}
  }
}

resource "google_secret_manager_secret_version" "opsdesk_db_host_v1" {
  secret      = google_secret_manager_secret.opsdesk_db_host.id
  secret_data = "10.20.0.10"
}

# 7. Least-privilege IAM: grant runtime SA access to DB password and host secrets
resource "google_secret_manager_secret_iam_member" "runtime_db_password_access" {
  secret_id = google_secret_manager_secret.opsdesk_db_password.id
  role      = "roles/secretmanager.secretAccessor"
  member    = "serviceAccount:${google_service_account.opsdesk_runtime.email}"
}

resource "google_secret_manager_secret_iam_member" "runtime_db_host_access" {
  secret_id = google_secret_manager_secret.opsdesk_db_host.id
  role      = "roles/secretmanager.secretAccessor"
  member    = "serviceAccount:${google_service_account.opsdesk_runtime.email}"
}