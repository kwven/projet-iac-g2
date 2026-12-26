variable "prefix" {
  description = "Préfixe des noms de ressources"
  type        = string
}

variable "location" {
  description = "Région Azure"
  type        = string
}

variable "address_space" {
  description = "Plages d'adresses du réseau virtuel"
  type        = list(string)
}

variable "allowed_ssh_ip" {
  description = "IP publique de la salle, seule autorisée en SSH"
  type        = string
}

variable "tags" {
  description = "Étiquettes des ressources réseau"
  type        = map(string)
  default     = {}
}
