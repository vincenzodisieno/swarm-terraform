terraform {
  required_version = ">= 1.6"

  required_providers {
    hcloud = {
      source  = "hetznercloud/hcloud"
      version = "~> 1.45"
    }
  }
}

locals {
  server_labels = {
    for name, config in var.servers : name => merge(config.labels, { cluster = var.name })
  }

  volume_labels = {
    for name, config in var.volumes : name => merge(config.labels, {
      cluster = var.name
      volume  = name
      subdirs = join(".", config.subdirs)
    })
  }
}

data "hcloud_ssh_key" "this" {
  name = var.ssh_key_name
}
