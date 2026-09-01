output "servers" {
  description = "Addresses and labels of every machine. The Ansible inventory reads the same facts from the Hetzner API rather than from here, so the two cannot drift."
  value       = module.cluster.servers
}

output "volumes" {
  description = "One entry per stack: which node holds it, the stable device path, where it is mounted and which subdirectories it carries."
  value       = module.cluster.volumes
}

output "network" {
  value = module.cluster.network
}
