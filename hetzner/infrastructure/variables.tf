variable "hcloud_token" {
  type        = string
  description = "Hetzner Cloud API token, read & write."
  sensitive   = true
}

variable "cloudflare_token" {
  type        = string
  sensitive   = true
  description = <<-EOT
    Cloudflare API token with Zone:DNS:Edit and Zone:Zone:Read on this zone only.

    A second token, separate from the one Traefik uses for ACME. Not duplication:
    Traefik's sits on a server forever and is pinned to that server's address,
    while this one is used from whichever machine runs Terraform and cannot be
    pinned to anything stable. Two consumers, two credentials, each revocable
    without touching the other.
  EOT
}

variable "cloudflare_zone_id" {
  type        = string
  description = "Zone id of vincenzodisieno.org. Not a secret: it identifies the zone, it does not grant anything."
}

variable "ssh_allowed_ips" {
  type        = list(string)
  description = <<-EOT
    Who may reach port 22 from the internet. Empty, because the VPN now exists:
    infrastructure1 carries wireguard, the tunnel routes 10.0.0.0/16, and SSH to
    a server's private address never crosses the public interface the Hetzner
    firewall guards.

    Setting this back to a list reopens the port and is a step backwards; if the
    tunnel is down, Hetzner's web console is the way in.
  EOT
  default     = []
}

variable "delete_protection" {
  type        = bool
  description = "False only for the length of a planned rebuild, then back to true."
  default     = true
}
