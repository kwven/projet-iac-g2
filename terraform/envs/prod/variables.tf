variable "groupe" {
  description = "Identifiant du groupe, par exemple g1"
  type        = string
}

variable "location" {
  description = "Région Azure"
  type        = string
  default     = "francecentral"
}

variable "vm_size" {
  description = "Taille de la machine virtuelle"
  type        = string
  default     = "Standard_B1s"

  validation {
    condition = contains(
      ["Standard_B1s", "Standard_B2s"], var.vm_size
    )
    error_message = "Taille non autorisée."
  }
}

variable "admin_username" {
  description = "Utilisateur administrateur de la VM"
  type        = string
  default     = "azureuser"
}

variable "allowed_ssh_ip" {
  description = "IP publique de la salle, seule autorisée en SSH"
  type        = string
}

variable "prefix" {
  description = "Préfixe des noms de ressources, propre à l'environnement"
  type        = string
}

variable "address_space" {
  description = "Plages d'adresses du réseau virtuel"
  type        = list(string)
}

variable "ssh_public_key" {
  description = "Clé publique SSH du pipeline (contenu, pas chemin)"
  type        = string
}

variable "environnement" {
  description = "Nom de l'environnement, repris dans les étiquettes"
  type        = string
}

variable "machines" {
  description = "Une entrée par VM, avec ses groupes Ansible"
  type        = map(list(string))
}
