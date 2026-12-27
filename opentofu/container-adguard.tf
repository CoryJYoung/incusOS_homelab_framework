resource "incus_instance" "adguard" {
  name     = "adguard"
  type     = "container"
  image    = "images:nixos/26.11"
  profiles = [incus_profile.homelab.name]

  config = {
    "limits.cpu"    = "1"
    "limits.memory" = "512MiB"
  }

  device {
    name = "config"
    type = "disk"
    properties = {
      path   = "/var/lib/private/AdGuardHome"
      pool   = incus_storage_volume.adguard_config.pool
      source = incus_storage_volume.adguard_config.name
    }
  }

  device { # Fixed MAC, so a router reservation survives updates
    name = "eth0"
    type = "nic"
    properties = {
      nictype = "bridged"
      parent  = var.lan_bridge
      hwaddr  = "02:00:00:00:00:04" # change between instances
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

output "adguard_ip" {
  value = incus_instance.adguard.ipv4_address
}