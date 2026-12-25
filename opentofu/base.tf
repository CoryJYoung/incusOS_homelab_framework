resource "incus_profile" "homelab" {
  name = "homelab"

  config = {
    "boot.autostart" = "true"
  }

  device {
    name = "eth0"
    type = "nic"
    properties = {
      nictype = "bridged"
      parent  = var.lan_bridge
    }
  }

  device {
    name = "root"
    type = "disk"
    properties = {
      path = "/"
      pool = var.config_pool
    }
  }
}