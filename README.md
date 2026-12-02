# terraform

The Hetzner Cloud side of a two-node Docker Swarm: servers, private network,
firewalls, volumes, floating IPs and the Cloudflare DNS records that point at
them. [ansible](https://github.com/vincenzodisieno/swarm-ansible) takes the bare
machines from here and turns them into the swarm.

## Layout

```
hetzner/
  modules/swarm-cluster/   servers, network, firewalls, volumes, floating IPs
  infrastructure/          the one cluster built from it, plus its DNS records
bin/
  tf                       runs terraform with the environment a directory needs
  bao-env                  reads that environment from OpenBao
tf.json                    which OpenBao paths feed which variables
```

The module takes a map of servers and volumes and labels each server with its
swarm role, so the Ansible inventory finds managers, workers and the ingress node
from the Hetzner API instead of from a hosts file.

## Secrets

None in the checkout. `bin/tf` asks OpenBao for the Hetzner and Cloudflare tokens
and the state-bucket keys, exports them as `TF_VAR_*` and `AWS_*` for the one
command, and they never touch disk. `tf.json` only names the store and the paths;
a directory can override it with a `tf.json` of its own.

State lives in an S3 bucket on the cluster's own Garage instance, with locking.

## Usage

```sh
bin/tf init  hetzner/infrastructure
bin/tf plan  hetzner/infrastructure
bin/tf apply hetzner/infrastructure
```

OpenBao is reached over the WireGuard VPN, so the tunnel has to be up first.
SSH is only open to `ssh_allowed_ips`; HTTP/HTTPS and WireGuard are the only
public ports.
