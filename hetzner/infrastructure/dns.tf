locals {
  dns_records = {
    starflash = {
      target = "public"
      server = "infrastructure1"
    }
    # The site's first name: it only redirects to the one above.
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

# Search Console domain verification. On the apex so the claim covers every
# subdomain. Public by design: it is served to anyone who queries the DNS.
resource "cloudflare_dns_record" "search_console" {
  zone_id = var.cloudflare_zone_id
  name    = "vincenzodisieno.org"
  type    = "TXT"
  ttl     = 1

  content = "google-site-verification=g3qfWAIGu3bCY2IR5Er4Dhy_SIQaX4hha2kD9_773iU"
}

# The site's own domain. Looked up by name, so no zone id has to be handed in: the
# token can read this zone and vincenzodisieno.org, and no other.
data "cloudflare_zone" "starflash" {
  filter = {
    name = "starflash.app"
  }
}

resource "cloudflare_dns_record" "starflash" {
  # The bare domain is the site; www only redirects to it.
  for_each = toset(["starflash.app", "www.starflash.app"])

  zone_id = data.cloudflare_zone.starflash.zone_id
  name    = each.key
  type    = "A"
  ttl     = 1
  proxied = false

  content = module.cluster.servers["infrastructure1"].public_ip
}

# Proves to Google that the domain is ours. It stays: Search Console checks it again.
resource "cloudflare_dns_record" "starflash_search_console" {
  zone_id = data.cloudflare_zone.starflash.zone_id
  name    = "starflash.app"
  type    = "TXT"
  ttl     = 1

  content = "google-site-verification=AVGbxlU90BiBtrwIcUGQc1iVje4YjDvTgV6Eu-3vqzU"
}
