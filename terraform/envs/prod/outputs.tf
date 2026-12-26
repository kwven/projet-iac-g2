output "public_ip" {
  description = "IP publique de la VM"
  value       = module.vm.public_ip
}

output "resource_group_name" {
  description = "Groupe de ressources, lu par configurer.sh"
  value       = module.network.resource_group_name
}

output "nsg_name" {
  description = "Groupe de sécurité réseau, lu par configurer.sh"
  value       = module.network.nsg_name
}
