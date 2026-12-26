resource "incus_storage_volume" "freshrss_config" {
  name = "freshrss_config"
  pool = var.config_pool

  lifecycle {
    prevent_destroy = true
  }
}