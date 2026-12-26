resource "incus_storage_volume" "immich_config" {
  name = "immich_config"
  pool = var.config_pool

  lifecycle {
    prevent_destroy = true
  }

  content_type = "block"
  config       = { size = "20GiB" }
}

resource "incus_storage_volume" "immich_photos" {
  name   = "immich_photos"
  pool   = var.bulk_pool
  config = { "initial.mode" = "0755" }

  lifecycle {
    prevent_destroy = true
  }
}