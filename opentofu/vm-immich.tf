resource "incus_instance" "immich" {
  name     = "immich"
  type     = "virtual-machine"
  image    = "images:nixos/26.11"
  profiles = [incus_profile.homelab.name]

  wait_for {
    type = "agent"
  }

  config = {
    "limits.cpu"          = "2"
    "limits.memory"       = "4GiB"
    "security.secureboot" = "false" #Needed for nixos to boot on incus
  }

  device {
    name = "config"
    type = "disk"
    properties = {
      pool   = incus_storage_volume.immich_config.pool
      source = incus_storage_volume.immich_config.name
    }
  }

  device {
    name = "photos"
    type = "disk"
    properties = {
      path   = "/var/lib/immich"
      pool   = incus_storage_volume.immich_photos.pool
      source = incus_storage_volume.immich_photos.name
    }
  }

  device { # Fixed MAC, so a router reservation survives updates
    name = "eth0"
    type = "nic"
    properties = {
      nictype = "bridged"
      parent  = var.lan_bridge
      hwaddr  = "02:00:00:00:00:06" # change between instances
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

output "immich_ip" {
  value = incus_instance.immich.ipv4_address
}