terraform {
  required_version = ">= 1.8"

  required_providers {
    incus = {
      source  = "lxc/incus"
      version = "~> 1.2"
    }
  }
}

provider "incus" {
  default_remote = var.incus_remote

  remote {
    name     = "docker"
    address  = "https://docker.io"
    protocol = "oci"
  }

  remote {
    name    = var.incus_remote
    address = var.incus_address
  }
}