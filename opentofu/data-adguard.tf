resource "incus_storage_volume" "adguard_config" {
  name = "adguard_config"
  pool = var.config_pool

  lifecycle {
    prevent_destroy = true
  }
}