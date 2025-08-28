terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 4.0"
    }
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
  zone    = var.zone
}

# Simple VPC/firewall (uses default network)
resource "google_compute_firewall" "allow_http" {
  name    = "allow-http-80"
  network = "default"

  allow {
    protocol = "tcp"
    ports    = ["80"]
  }

  target_tags = ["http-server"]
  description = "Allow HTTP ingress"
}

# Instance Template
resource "google_compute_instance_template" "web_template" {
  name_prefix = "${var.instance_name_prefix}-tmpl-"

  tags = ["http-server"]

  disk {
    auto_delete  = true
    boot         = true
    initialize_params {
      image = "debian-cloud/debian-11"
      size  = 10
      type  = "pd-standard"
    }
  }

  network_interface {
    network = "default"
    access_config { } # Allocate ephemeral public IP per instance
  }

  metadata_startup_script = file("startup-script.sh")

  machine_type = var.machine_type
  labels = {
    app = "web"
  }
}

# Regional Managed Instance Group
resource "google_compute_region_instance_group_manager" "web_mig" {
  name               = "${var.instance_name_prefix}-mig"
  base_instance_name = var.instance_name_prefix
  region             = var.region
  version {
    instance_template = google_compute_instance_template.web_template.self_link
  }
  target_size = var.instance_count

  named_port {
    name = "http"
    port = 80
  }
}

# Health check
resource "google_compute_health_check" "http_hc" {
  name = "http-health-check"
  http_health_check {
    port        = 80
    request_path = "/"
  }
  check_interval_sec  = 10
  timeout_sec         = 5
  healthy_threshold   = 2
  unhealthy_threshold = 2
}

# Backend service (global) using the regional instance group
resource "google_compute_backend_service" "default" {
  name                            = "web-backend-service"
  protocol                        = "HTTP"
  port_name                       = "http"
  timeout_sec                     = 10
  health_checks                   = [google_compute_health_check.http_hc.self_link]
  load_balancing_scheme           = "EXTERNAL"

  backend {
    group = google_compute_region_instance_group_manager.web_mig.instance_group
  }
}

# URL map, HTTP proxy, and global forwarding rule
resource "google_compute_url_map" "web_map" {
  name            = "web-url-map"
  default_service = google_compute_backend_service.default.self_link
}

resource "google_compute_target_http_proxy" "http_proxy" {
  name    = "http-proxy"
  url_map = google_compute_url_map.web_map.self_link
}

resource "google_compute_global_forwarding_rule" "http_forward" {
  name       = "http-forwarding-rule"
  port_range = "80"
  target     = google_compute_target_http_proxy.http_proxy.self_link
  load_balancing_scheme = "EXTERNAL"
  ip_protocol = "TCP"
  # Let GCP allocate an ephemeral external IP (will be created as a global address)
}
