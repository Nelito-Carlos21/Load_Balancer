terraform {
  backend "gcs" {
    bucket = "YOUR_GCS_BUCKET_NAME" # <- change this
    prefix = "terraform/state/gcp-instance-template-ig-lb"
  }
}
