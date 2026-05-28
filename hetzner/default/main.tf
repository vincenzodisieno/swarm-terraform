terraform {
  required_providers {
    hcloud = {
      source  = "hetznercloud/hcloud"
      version = "~> 1.45"
    }
  }
}

variable "hcloud_token" {
  type        = string
  description = "Hetzner Cloud API Token"
  sensitive   = true
}

provider "hcloud" {
  token = var.hcloud_token
}


resource "hcloud_network" "private_net" {
  name     = "infrastructure-network"
  ip_range = "10.0.0.0/16"
}

resource "hcloud_network_subnet" "private_subnet" {
  network_id   = hcloud_network.private_net.id
  type         = "cloud"
  network_zone = "eu-central"
  ip_range     = "10.0.1.0/24"
}

resource "hcloud_firewall" "main_firewall" {
  name = "main-firewall"

  rule {
    direction  = "in"
    protocol   = "tcp"
    port       = "80"
    source_ips = ["0.0.0.0/0", "::/0"]
  }
  rule {
    direction  = "in"
    protocol   = "tcp"
    port       = "443"
    source_ips = ["0.0.0.0/0", "::/0"]
  }
  rule {
    direction = "in"
    protocol  = "tcp"
    port      = "22"
    source_ips = [
      "0.0.0.0/0",
      "::/0"
    ]
  }
  rule {
    direction  = "in"
    protocol   = "tcp"
    port       = "2377"
    source_ips = ["0.0.0.0/0", "::/0"]
  }
  rule {
    direction  = "in"
    protocol   = "tcp"
    port       = "7946"
    source_ips = ["0.0.0.0/0", "::/0"]
  }
  rule {
    direction  = "in"
    protocol   = "udp"
    port       = "7946"
    source_ips = ["0.0.0.0/0", "::/0"]
  }
  rule {
    direction  = "in"
    protocol   = "udp"
    port       = "4789"
    source_ips = ["0.0.0.0/0", "::/0"]
  }
}

data "hcloud_ssh_key" "personale_key" {
  name = "personale"
}

resource "hcloud_server" "infrastructure" {
  for_each    = toset(["infrastructure1", "infrastructure2"])
  name        = each.key
  image       = "ubuntu-24.04"
  server_type = "cx23"
  location    = "nbg1"
  
  ssh_keys     = [data.hcloud_ssh_key.personale_key.id]
  
  firewall_ids = [hcloud_firewall.main_firewall.id]
  depends_on = [
    hcloud_network_subnet.private_subnet
  ]
}

resource "hcloud_server_network" "infrastructure_net_attachment" {
  for_each   = hcloud_server.infrastructure
  server_id  = each.value.id
  network_id = hcloud_network.private_net.id
}

output "server_public_ips" {
  description = "Public IP addresses of the servers"
  value = {
    for name, server in hcloud_server.infrastructure : name => server.ipv4_address
  }
}