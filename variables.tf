variable "project_id" {
  description = "GCP project ID"
  type        = string
}

variable "region" {
  description = "GCP region for regional instance group"
  type        = string
  default     = "us-central1"
}

variable "zone" {
  description = "GCP zone for instances"
  type        = string
  default     = "us-central1-a"
}

variable "machine_type" {
  description = "Instance machine type"
  type        = string
  default     = "e2-micro"
}

variable "instance_count" {
  description = "Initial size of the managed instance group"
  type        = number
  default     = 2
}

variable "instance_name_prefix" {
  description = "Prefix for instances"
  type        = string
  default     = "web-server"
}
