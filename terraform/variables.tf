variable "project_id" {
  type        = string
  description = "The GCP project ID to deploy resources into"
  default     = "alpine-bond-501500-f8"
}

variable "region" {
  type        = string
  description = "Primary GCP region for resources"
  default     = "us-central1"
}

variable "image_tag" {
  type        = string
  description = "Initial bootstrap image tag; subsequent updates managed by CI/CD"
  default     = "latest"
}
