variable "name" {
  type        = string
  description = "Cluster name. Prefixes every resource and tags every server, so two clusters can share an account without colliding."
}

variable "location" {
  type        = string
  description = "Hetzner location for the servers, e.g. nbg1."
}

variable "network_zone" {
  type        = string
  description = "Network zone of the private subnet, e.g. eu-central. Must contain `location`."
}

variable "network_cidr" {
  type        = string
  description = "Address range of the private network. Firewall rules that say `private` mean this."
  default     = "10.0.0.0/16"
}

variable "subnet_cidr" {
  type        = string
  description = "Address range of the subnet the servers sit in. Must be inside network_cidr."
  default     = "10.0.1.0/24"
}

variable "ssh_key_name" {
  type        = string
  description = "Name of an SSH key already uploaded to the Hetzner project. Looked up, never created: the private half is not Terraform's business."
}

variable "servers" {
  description = <<-EOT
    The machines, keyed by hostname.

    `private_ip` is fixed rather than left to DHCP because the swarm advertises
    itself on it: an address that can move on a reboot is a cluster that can
    partition on a reboot.

    `labels` is the interface to everything downstream. Firewalls attach by
    matching them (see `firewalls`), and the Ansible inventory reads them to
    decide which node manages the swarm and which Docker node labels to set. A
    machine's role is stated here, once, and nowhere else.
  EOT

  type = map(object({
    server_type = string
    image       = optional(string, "ubuntu-24.04")
    private_ip  = string
    labels      = optional(map(string), {})
    backups     = optional(bool, false)
  }))
}

variable "ssh_allowed_ips" {
  type        = list(string)
  description = <<-EOT
    Who may reach port 22, in CIDR form. Feeds the built-in `base` firewall.

    Deliberately without a default: leaving SSH open to the whole internet is
    what this exists to stop, and a default would let that keep happening by
    omission.

    Empty closes port 22 on the public interface entirely, which is where a
    cluster with a working VPN ends up: the tunnel puts you on the private
    network, and Hetzner's firewall does not police that, so SSH to a server's
    private address keeps working with no rule at all. Do not try to express
    that by listing the tunnel's subnet - it is not what the public interface
    sees, and it would match nothing.

    A home connection usually has a changing address, so a list of them will
    lock you out eventually. That is survivable and not a reason to widen it:
    Hetzner's web console reaches the machine without SSH at all, so the
    recovery is to edit this list and re-apply, never to reopen the port.
  EOT
}

variable "extra_firewalls" {
  description = <<-EOT
    Firewalls beyond the three the module already ships (see firewalls.tf:
    `base`, `http`, `swarm`), keyed by name and attached to whichever servers
    carry matching labels rather than to a hand-maintained list of server ids.

    `label_selector` is Hetzner's own syntax - `swarm=true` for a value,
    or `ingress` for "carries this key at all".

    Reusing a built-in key replaces that firewall outright, which is the escape
    hatch for a cluster that genuinely needs different rules without forking the
    module to get them.
  EOT

  type = map(object({
    label_selector = string
    rules = list(object({
      description = string
      direction   = optional(string, "in")
      protocol    = string
      port        = optional(string)
      source_ips  = list(string)
    }))
  }))

  default = {}
}

variable "volumes" {
  description = <<-EOT
    Block storage, keyed by volume name, with one subdirectory per service that
    stores anything on it.

    A volume is not one per stack: Hetzner charges a minimum of 10 GB each, and
    the platform's own services - a reverse proxy's certificates, a secret
    store's raft, a VPN's peer configuration - together do not fill one. They
    share a volume named for what they are rather than paying for four. An
    application with data worth moving or restoring on its own gets its own.

    `server` is a key of `servers`. A Hetzner volume attaches to exactly one
    machine at a time, so this also decides where everything sharing it can run -
    the constraint is real and is better stated here than discovered at deploy
    time.
  EOT

  type = map(object({
    size              = number
    server            = string
    subdirs           = optional(list(string), [])
    labels            = optional(map(string), {})
    delete_protection = optional(bool)
  }))

  default = {}

  validation {
    condition     = alltrue([for v in var.volumes : v.size >= 10])
    error_message = "Hetzner volumes start at 10 GB; a smaller size is rejected by the API, not rounded up."
  }
}

variable "floating_ips" {
  description = <<-EOT
    Addresses that belong to a stack rather than to a machine, keyed by the
    stack's name.

    A server's own address dies with the server. A floating one is reassigned,
    so a service whose clients hold its address in their configuration - a VPN
    endpoint above all - can be moved to another machine, or to a machine of its
    own, without anyone reconfiguring anything. Paired with that stack's volume,
    the move carries both the address and the data.

    Assigning it is only half the job: Hetzner routes the address to the server
    but does not configure it inside the operating system. Ansible reads these
    back from the API and adds them to the interface.
  EOT

  type = map(object({
    type   = optional(string, "ipv4")
    server = string
    labels = optional(map(string), {})
  }))

  default = {}
}

variable "delete_protection" {
  type        = bool
  description = <<-EOT
    Refuse deletion of servers, network and volumes.

    Hetzner couples rebuild protection to this one, so both move together: with
    it on, reinstalling a machine's operating system is also refused. That is
    deliberate - both are ways to lose a running node by accident - but it means
    a planned rebuild has to turn this off first, on purpose.
  EOT
  default     = true
}
