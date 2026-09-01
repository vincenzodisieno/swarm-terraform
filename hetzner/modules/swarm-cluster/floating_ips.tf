resource "hcloud_floating_ip" "this" {
  for_each = var.floating_ips

  name = "${var.name}-${each.key}"
  type = each.value.type

  server_id = hcloud_server.this[each.value.server].id

  delete_protection = var.delete_protection

  labels = merge(each.value.labels, {
    cluster = var.name
    stack   = each.key
  })
}
