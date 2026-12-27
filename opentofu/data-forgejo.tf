resource "incus_storage_volume" "forgejo_config" {
  name = "forgejo_config"
  pool = var.config_pool

  lifecycle {
    prevent_destroy = true
  }

  content_type = "block"
  config       = { size = "20GiB" }
}