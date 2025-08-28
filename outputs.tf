output "load_balancer_forwarding_rule" {
  description = "Global forwarding rule (external) - IP and port"
  value       = google_compute_global_forwarding_rule.http_forward.self_link
}

output "load_balancer_ip" {
  description = "IP address for the HTTP load balancer (global IP)"
  value       = google_compute_global_forwarding_rule.http_forward.ip_address
  # Note: ip_address may be empty until the forwarding rule is provisioned. Use `terraform apply` and inspect outputs.
}
