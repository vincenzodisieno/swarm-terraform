resource "hcloud_volume" "this" {
  for_each = var.volumes

  name = "${var.name}-${each.key}"
  size = each.value.size

  server_id = hcloud_server.this[each.value.server].id

  labels = local.volume_labels[each.key]

  format    = "ext4"
  automount = false

  delete_protection = each.value.delete_protection != null ? each.value.delete_protection : var.delete_protection
}
