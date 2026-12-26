resource "incus_instance" "freshrss" {
  name     = "freshrss"
  type     = "container"
  image    = "docker:freshrss/freshrss:1.31.1"
  profiles = [incus_profile.homelab.name]

  config = {
    "limits.cpu"    = "1"
    "limits.memory" = "512MiB"
  }

  device {
    name = "config"
    type = "disk"
    properties = {
      path   = "/var/www/FreshRSS/data"
      pool   = incus_storage_volume.freshrss_config.pool
      source = incus_storage_volume.freshrss_config.name
    }
  }

  device { # Fixed MAC, so a router reservation survives updates
    name = "eth0"
    type = "nic"
    properties = {
      nictype = "bridged"
      parent  = var.lan_bridge
      hwaddr  = "02:00:00:00:00:02" # change between instances
    }
  }
}

output "freshrss_ip" {
  value = incus_instance.freshrss.ipv4_address
}