locals {
  builtin_firewalls = {
    base = {
      label_selector = "cluster=${var.name}"

      rules = length(var.ssh_allowed_ips) > 0 ? [
        {
          description = "ssh"
          direction   = "in"
          protocol    = "tcp"
          port        = "22"
          source_ips  = var.ssh_allowed_ips
        },
      ] : []
    }

    http = {
      label_selector = "ingress=true"
      rules = [
        {
          description = "http"
          direction   = "in"
          protocol    = "tcp"
          port        = "80"
          source_ips  = ["0.0.0.0/0", "::/0"]
        },
        {
          description = "https"
          direction   = "in"
          protocol    = "tcp"
          port        = "443"
          source_ips  = ["0.0.0.0/0", "::/0"]
        },
      ]
    }

    swarm = {
      label_selector = "swarm=true"
      rules = [
        {
          description = "swarm control plane"
          direction   = "in"
          protocol    = "tcp"
          port        = "2377"
          source_ips  = [var.network_cidr]
        },
        {
          description = "swarm node discovery"
          direction   = "in"
          protocol    = "tcp"
          port        = "7946"
          source_ips  = [var.network_cidr]
        },
        {
          description = "swarm node discovery"
          direction   = "in"
          protocol    = "udp"
          port        = "7946"
          source_ips  = [var.network_cidr]
        },
        {
          description = "swarm overlay data path"
          direction   = "in"
          protocol    = "udp"
          port        = "4789"
          source_ips  = [var.network_cidr]
        },
      ]
    }
  }

  firewalls = {
    for name, firewall in merge(local.builtin_firewalls, var.extra_firewalls) :
    name => firewall if length(firewall.rules) > 0
  }
}

resource "hcloud_firewall" "this" {
  for_each = local.firewalls

  name = "${var.name}-${each.key}"

  apply_to {
    label_selector = each.value.label_selector
  }

  dynamic "rule" {
    for_each = each.value.rules

    content {
      description = rule.value.description
      direction   = rule.value.direction
      protocol    = rule.value.protocol
      port        = rule.value.protocol == "icmp" ? null : rule.value.port
      source_ips  = rule.value.source_ips
    }
  }
}
