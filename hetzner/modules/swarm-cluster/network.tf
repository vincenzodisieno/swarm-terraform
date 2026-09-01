resource "hcloud_network" "this" {
  name              = "${var.name}-network"
  ip_range          = var.network_cidr
  delete_protection = var.delete_protection
}

resource "hcloud_network_subnet" "this" {
  network_id   = hcloud_network.this.id
  type         = "cloud"
  network_zone = var.network_zone
  ip_range     = var.subnet_cidr
}

resource "hcloud_server_network" "this" {
  for_each = var.servers

  server_id  = hcloud_server.this[each.key].id
  network_id = hcloud_network.this.id
  ip         = each.value.private_ip

  depends_on = [hcloud_network_subnet.this]
}
