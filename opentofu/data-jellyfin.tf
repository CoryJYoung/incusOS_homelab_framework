resource "incus_storage_volume" "jellyfin_config" {
  name = "jellyfin_config"
  pool = var.config_pool

  lifecycle {
    prevent_destroy = true
  }
}

resource "incus_storage_volume" "jellyfin_media" {
  name   = "jellyfin_media"
  pool   = var.bulk_pool
  config = { "initial.mode" = "0755" }

  lifecycle {
    prevent_destroy = true
  }
}