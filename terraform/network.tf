resource "google_compute_network" "opsdesk_vpc" {
  name                    = "opsdesk-vpc"
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "opsdesk_subnet" {
  name                     = "opsdesk-us-central1"
  ip_cidr_range            = "10.20.0.0/24"
  region                   = "us-central1"
  network                  = google_compute_network.opsdesk_vpc.id
  private_ip_google_access = true
}