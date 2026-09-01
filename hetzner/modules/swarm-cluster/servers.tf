resource "hcloud_server" "this" {
  for_each = var.servers

  name        = each.key
  image       = each.value.image
  server_type = each.value.server_type
  location    = var.location

  ssh_keys = [data.hcloud_ssh_key.this.id]
  labels   = local.server_labels[each.key]
  backups  = each.value.backups

  ignore_remote_firewall_ids = true

  delete_protection  = var.delete_protection
  rebuild_protection = var.delete_protection

  lifecycle {
    ignore_changes = [image, ssh_keys]
  }
}
