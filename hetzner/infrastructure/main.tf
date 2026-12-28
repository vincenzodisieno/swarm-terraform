terraform {
  required_version = ">= 1.10"

  required_providers {
    hcloud = {
      source  = "hetznercloud/hcloud"
      version = "~> 1.45"
    }
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "~> 5.0"
    }
  }

  backend "s3" {
    bucket = "terraform-state"
    key    = "hetzner/infrastructure/terraform.tfstate"
    region = "garage"

    endpoints = {
      s3 = "https://s3.vincenzodisieno.org"
    }

    use_path_style              = true
    skip_credentials_validation = true
    skip_region_validation      = true
    skip_requesting_account_id  = true
    skip_metadata_api_check     = true

    use_lockfile = true
  }
}

provider "hcloud" {
  token = var.hcloud_token
}

provider "cloudflare" {
  api_token = var.cloudflare_token
}

module "cluster" {
  source = "../modules/swarm-cluster"

  name         = "infrastructure"
  location     = "nbg1"
  network_zone = "eu-central"
  ssh_key_name = "personale"

  network_cidr = "10.0.0.0/16"
  subnet_cidr  = "10.0.1.0/24"

  ssh_allowed_ips = var.ssh_allowed_ips

  servers = {
    infrastructure1 = {
      server_type = "cx23"
      private_ip  = "10.0.1.1"
      labels = {
        role    = "manager"
        swarm   = "true"
        ingress = "true"
        vpn     = "true"
      }
    }

    infrastructure2 = {
      server_type = "cx23"
      private_ip  = "10.0.1.2"
      labels = {
        role  = "worker"
        swarm = "true"
      }
    }
  }

  volumes = {
    internals = {
      size    = 10
      server  = "infrastructure1"
      subdirs = ["traefik", "openbao", "wireguard", "garage", "vaultwarden", "backups"]
    }

    metanalysis = {
      size    = 10
      server  = "infrastructure2"
      subdirs = ["postgres"]
    }
  }

  extra_firewalls = {
    vpn = {
      label_selector = "vpn=true"
      rules = [
        {
          description = "wireguard"
          protocol    = "udp"
          port        = "51820"
          source_ips  = ["0.0.0.0/0", "::/0"]
        },
      ]
    }
  }

  delete_protection = var.delete_protection
}
