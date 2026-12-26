resource "incus_storage_volume" "uptime_kuma_config" {
  name = "uptime_kuma_config"
  pool = var.config_pool

  lifecycle {
    prevent_destroy = true
  }
}