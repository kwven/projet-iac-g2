variable "prefix" {
  description = "Préfixe des noms de ressources"
  type        = string
}

variable "location" {
  description = "Région Azure"
  type        = string
}

variable "resource_group_name" {
  description = "Groupe de ressources qui accueille la VM"
  type        = string
}

variable "subnet_id" {
  description = "Sous-réseau de la carte réseau"
  type        = string
}

variable "vm_size" {
  description = "Taille de la machine virtuelle"
  type        = string
  default     = "Standard_B1s"
}

variable "admin_username" {
  description = "Utilisateur administrateur de la VM"
  type        = string
  default     = "azureuser"
}

variable "ssh_public_key" {
  description = "Contenu de la clé publique SSH (pas son chemin)"
  type        = string
}

variable "tags" {
  description = "Étiquettes de la VM"
  type        = map(string)
}
