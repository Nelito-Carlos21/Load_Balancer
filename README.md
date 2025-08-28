# GCP Instance Template + Managed Instance Group + HTTP Load Balancer

This repository contains Terraform files and simple startup assets to create:
- an Instance Template
- a Managed Instance Group (regional)
- a Global HTTP Load Balancer (external)
- a Firewall rule to allow HTTP (port 80)

## What's included
- `backend.tf` - Terraform remote state backend (Google Cloud Storage). Edit bucket name before use.
- `variables.tf` - Input variables.
- `main.tf` - Resources: instance template, regional managed instance group, health check, backend service, URL map, HTTP proxy and forwarding rule, firewall.
- `startup-script.sh` - Simple startup script that installs nginx and writes an index page with the instance hostname/IP.
- `index.html` - example content used by the startup script.
- `.gitignore` - standard ignores
- `outputs.tf` - outputs with useful URLs

## Pre-requisites
1. Install Terraform (v1.0+ recommended).
2. Install and configure `gcloud` and authenticate (`gcloud auth login`).
3. Enable required APIs in your GCP project:
   ```
   gcloud services enable compute.googleapis.com cloudresourcemanager.googleapis.com
   ```
4. Create a GCS bucket for Terraform remote state (or remove/ignore `backend.tf` if you prefer local state).

## Quick steps

1. Edit `backend.tf`:
   - Replace `YOUR_GCS_BUCKET_NAME` with the bucket you created.
   - Replace `YOUR_PROJECT_ID` with your project id.
   - (Optional) adjust the `region` variable in `variables.tf`.

2. Initialize Terraform:
   ```
   terraform init
   ```

3. Plan:
   ```
   terraform plan -var="project_id=YOUR_PROJECT_ID" -var="region=us-central1" -var="zone=us-central1-a"
   ```

4. Apply:
   ```
   terraform apply -var="project_id=YOUR_PROJECT_ID" -var="region=us-central1" -var="zone=us-central1-a"
   ```

5. After apply finishes, Terraform outputs will show the external IP for the HTTP Load Balancer. Open it in your browser.

## Notes & tips
- The startup script installs `nginx` and writes a simple page that shows the instance's hostname. You can adapt it to deploy your app.
- If you prefer HTTPS, add a managed SSL certificate and switch to `target_https_proxy`. That is left as an exercise.
- If you plan to put this into a GitHub repository, commit all files (except the `.tfstate`), push, and create a release or ZIP for distribution.

## Clean up
To avoid charges, destroy the resources when done:
```
terraform destroy -var="project_id=YOUR_PROJECT_ID" -var="region=us-central1" -var="zone=us-central1-a"
```
Then remove the GCS bucket if you created one just for state.

