output "resource_group_name" {
  description = "Nom du groupe de ressources"
  value       = azurerm_resource_group.rg.name
}

output "location" {
  description = "Région du groupe de ressources"
  value       = azurerm_resource_group.rg.location
}

output "subnet_id" {
  description = "Identifiant du sous-réseau"
  value       = azurerm_subnet.subnet.id
}

output "nsg_name" {
  description = "Nom du groupe de sécurité réseau"
  value       = azurerm_network_security_group.nsg.name
}
