resource "incus_instance" "jellyfin" {
  name     = "jellyfin"
  type     = "container"
  image    = "images:nixos/26.11"
  profiles = [incus_profile.homelab.name]

  config = {
    "limits.cpu"    = "2"
    "limits.memory" = "2GiB"
  }

  device {
    name = "config"
    type = "disk"
    properties = {
      path   = "/var/lib/jellyfin"
      pool   = incus_storage_volume.jellyfin_config.pool
      source = incus_storage_volume.jellyfin_config.name
    }
  }

  device {
    name = "media"
    type = "disk"
    properties = {
      path   = "/media"
      pool   = incus_storage_volume.jellyfin_media.pool
      source = incus_storage_volume.jellyfin_media.name
    }
  }

  device { # Fixed MAC, so a router reservation survives updates
    name = "eth0"
    type = "nic"
    properties = {
      nictype = "bridged"
      parent  = var.lan_bridge
      hwaddr  = "02:00:00:00:00:03" # change between instances
    }
  }

  file {
    content            = file("${path.module}/../nix/authorized_keys")
    target_path        = "/root/.ssh/authorized_keys"
    mode               = "0600"
    create_directories = true
  }

  lifecycle {
    ignore_changes = [image, file]
  }
}

output "jellyfin_ip" {
  value = incus_instance.jellyfin.ipv4_address
}