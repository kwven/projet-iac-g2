output "machines" {
  description = "Adresses et groupes Ansible de chaque VM, lus par generer-inventaire.sh"
  value = {
    for cle, vm in module.vm : vm.vm_name => {
      public_ip  = vm.public_ip
      private_ip = vm.private_ip
      groupes    = var.machines[cle]
    }
  }
}

output "resource_group_name" {
  description = "Groupe de ressources, lu par configurer.sh"
  value       = module.network.resource_group_name
}

output "nsg_name" {
  description = "Groupe de sécurité réseau, lu par configurer.sh"
  value       = module.network.nsg_name
}
