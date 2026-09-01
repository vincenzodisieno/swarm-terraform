output "servers" {
  description = "Everything about each machine that something downstream needs: addresses, labels, and the private address the swarm must advertise on."

  value = {
    for name, server in hcloud_server.this : name => {
      id         = server.id
      public_ip  = server.ipv4_address
      private_ip = var.servers[name].private_ip
      labels     = local.server_labels[name]
    }
  }
}

output "volumes" {
  description = <<-EOT
    `device` is the /dev/disk/by-id symlink, which is the only name for the disk
    that survives a reboot - the kernel's /dev/sdX ordering does not.
    `mount_point` and `subdirs` are what Ansible builds the filesystem layout
    from, one subdirectory per service sharing the volume.
  EOT

  value = {
    for name, volume in hcloud_volume.this : name => {
      id          = volume.id
      device      = volume.linux_device
      server      = var.volumes[name].server
      mount_point = "/mnt/${name}"
      subdirs     = var.volumes[name].subdirs
    }
  }
}

output "floating_ips" {
  description = "One entry per stack that owns an address of its own."

  value = {
    for stack, ip in hcloud_floating_ip.this : stack => {
      id      = ip.id
      address = ip.ip_address
      server  = var.floating_ips[stack].server
    }
  }
}

output "network" {
  description = "The private network, for anything that has to name the range rather than an address."

  value = {
    id          = hcloud_network.this.id
    cidr        = var.network_cidr
    subnet_cidr = var.subnet_cidr
  }
}
