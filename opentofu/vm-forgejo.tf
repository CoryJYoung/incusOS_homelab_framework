resource "incus_instance" "forgejo" {
  name     = "forgejo"
  type     = "virtual-machine"
  image    = "images:nixos/26.11"
  profiles = [incus_profile.homelab.name]

  wait_for {
    type = "agent"
  }

  config = {
    "limits.cpu"          = "2"
    "limits.memory"       = "2GiB"
    "security.secureboot" = "false" #Needed for nixos to boot on incus
  }

  device {
    name = "config"
    type = "disk"
    properties = {
      pool   = incus_storage_volume.forgejo_config.pool
      source = incus_storage_volume.forgejo_config.name
    }
  }

  device { # Fixed MAC, so a router reservation survives updates
    name = "eth0"
    type = "nic"
    properties = {
      nictype = "bridged"
      parent  = var.lan_bridge
      hwaddr  = "02:00:00:00:00:05" # change between instances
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

output "forgejo_ip" {
  value = incus_instance.forgejo.ipv4_address
}