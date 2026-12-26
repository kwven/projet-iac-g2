module "network" {
  source = "../../modules/network"

  prefix         = var.prefix
  location       = var.location
  address_space  = var.address_space
  allowed_ssh_ip = var.allowed_ssh_ip
}

module "vm" {
  source = "../../modules/vm"

  prefix              = var.prefix
  location            = module.network.location
  resource_group_name = module.network.resource_group_name
  subnet_id           = module.network.subnet_id
  vm_size             = var.vm_size
  admin_username      = var.admin_username
  ssh_public_key      = var.ssh_public_key

  tags = {
    environnement = "prod"
    groupe        = var.groupe
  }
}
