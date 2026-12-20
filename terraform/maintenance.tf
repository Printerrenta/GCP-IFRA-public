resource "google_cloud_scheduler_job" "maintenance" {
  count            = var.microservices_enabled ? 1 : 0
  project          = var.project_id
  region           = var.region
  name             = "rental-maintenance-check"
  schedule         = "0 7 * * *"
  time_zone        = "Europe/Vilnius"
  attempt_deadline = "120s"
  retry_config { retry_count = 3 }
  http_target {
    uri         = "${var.microservice_urls["rental"]}/internal/maintenance/check"
    http_method = "POST"
    oidc_token {
      service_account_email = google_service_account.micro["outbox-scheduler"].email
      audience              = var.microservice_urls["rental"]
    }
  }
  depends_on = [google_project_service.micro, google_cloud_run_v2_service_iam_member.micro]
}
