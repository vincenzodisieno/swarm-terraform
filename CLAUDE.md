# CLAUDE.md

Terraform for the Hetzner side of the swarm: servers, network, firewalls,
volumes, floating IPs and the Cloudflare DNS records. `README.md` explains the
layout. Always run it through `bin/tf <command> <directory>`, which takes the
tokens from OpenBao for that one command; no secret is ever written into this
checkout, and state lives in the Garage bucket, never on disk.

## The public copy

This repository stays private because its early history holds credentials that
have since been revoked. What the world sees is a separate repository,
https://github.com/vincenzodisieno/swarm-terraform, built by
`/home/lh/Documents/progetti/public-export/export.sh`: a fresh clone of the local
`master` with the paths listed in the script removed from every commit, then
scanned with gitleaks. The rewrite is deterministic, so each update is a
fast-forward.

Keep it current. Whenever a session ends with commits that the public copy
lacks, propose the update to the owner:

```bash
cd /home/lh/Documents/progetti/public-export
./export.sh terraform
git -C out/terraform fetch -q public
git -C out/terraform log --oneline public/master..master   # what would go out
git -C out/terraform push public master
```

The export reads committed history only, and the push publishes, so it waits
for the owner's go-ahead. A file that must never go public is added to the
script's path list before the next export, not deleted from the public copy
afterwards. If the push is ever rejected as non-fast-forward, the export itself
changed: find out why before forcing anything.
