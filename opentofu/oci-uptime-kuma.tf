resource "incus_instance" "uptime_kuma" {
  name     = "uptime-kuma"
  type     = "container"
  image    = "docker:louislam/uptime-kuma:2.5.13"
  profiles = [incus_profile.homelab.name]

  config = {
    "limits.cpu"    = "1"
    "limits.memory" = "512MiB"
  }

  device {
    name = "config"
    type = "disk"
    properties = {
      path   = "/app/data"
      pool   = incus_storage_volume.uptime_kuma_config.pool
      source = incus_storage_volume.uptime_kuma_config.name
    }
  }

  device { # Fixed MAC, so a router reservation survives updates
    name = "eth0"
    type = "nic"
    properties = {
      nictype = "bridged"
      parent  = var.lan_bridge
      hwaddr  = "02:01:45:20:20:01" # change between instances
    }
  }
}

output "uptime_kuma_ip" {
  value = incus_instance.uptime_kuma.ipv4_address
}