terraform {
  required_version = ">= 1.5.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
  }

  backend "gcs" {
    bucket = "alpine-bond-501500-f8-tfstate"
    prefix = "terraform/state"
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}

# Artifact Registry Repository
resource "google_artifact_registry_repository" "opsdesk_repo" {
  repository_id = "opsdesk-repo"
  location      = var.region
  format        = "DOCKER"
  description   = "Docker repository for OpsDesk container images"
}

# Cloud Run v2 Service
resource "google_cloud_run_v2_service" "opsdesk" {
  name     = "opsdesk-api"
  location = var.region
  ingress  = "INGRESS_TRAFFIC_ALL"



  template {
    revision        = "opsdesk-api-${var.app_version}"
    service_account = google_service_account.opsdesk_runtime.email
    containers {
      image = "${var.region}-docker.pkg.dev/${var.project_id}/opsdesk-repo/opsdesk-api:${var.image_tag}"

      env {
        name = "OPSDESK_API_KEY"
        value_source {
          secret_key_ref {
            secret  = google_secret_manager_secret.opsdesk_api_key.secret_id
            version = "latest"
          }
        }
      }
      env {
        name  = "APP_VERSION"
        value = var.app_version
      }
      ports {
        container_port = 8080

      }

    }

    vpc_access {
      network_interfaces {
        network    = google_compute_network.opsdesk_vpc.name
        subnetwork = google_compute_subnetwork.opsdesk_subnet.name
      }
      egress = "PRIVATE_RANGES_ONLY"
    }
  }

  traffic {
    type     = "TRAFFIC_TARGET_ALLOCATION_TYPE_REVISION"
    revision = "opsdesk-api-${var.app_version}"
    percent  = 100
  }

  depends_on = [
    google_secret_manager_secret_iam_member.runtime_secret_access
  ]


  # Prevent Terraform from overwriting the container image or revision labels deployed by GitHub Actions
  lifecycle {
    ignore_changes = [
      template[0].containers[0].image,
      template[0].revision,
      template[0].labels,
      client,
      client_version
    ]
  }
}


# Allow Public Unauthenticated Invocations
resource "google_cloud_run_v2_service_iam_member" "public_invoker" {
  project  = google_cloud_run_v2_service.opsdesk.project
  location = google_cloud_run_v2_service.opsdesk.location
  name     = google_cloud_run_v2_service.opsdesk.name
  role     = "roles/run.invoker"
  member   = "allUsers"
}

