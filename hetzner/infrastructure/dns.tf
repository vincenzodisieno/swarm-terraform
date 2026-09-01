locals {
  dns_records = {
    metanalysis = {
      target = "public"
      server = "infrastructure1"
    }
    "api-metanalysis" = {
      target = "public"
      server = "infrastructure1"
    }
    bao = {
      target = "private"
      server = "infrastructure1"
    }
    s3 = {
      target = "private"
      server = "infrastructure1"
    }
    traefik = {
      target = "private"
      server = "infrastructure1"
    }
    garage = {
      target = "private"
      server = "infrastructure1"
    }
    vault = {
      target = "public"
      server = "infrastructure1"
    }
  }
}

resource "cloudflare_dns_record" "this" {
  for_each = local.dns_records

  zone_id = var.cloudflare_zone_id
  name    = each.key
  type    = "A"
  ttl     = 1
  proxied = false

  content = each.value.target == "private" ? module.cluster.servers[each.value.server].private_ip : module.cluster.servers[each.value.server].public_ip
}
