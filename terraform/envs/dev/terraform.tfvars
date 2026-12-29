groupe         = "g2"
environnement  = "dev"
prefix         = "projet-g2-dev"
address_space  = ["10.0.0.0/16"]
allowed_ssh_ip = "196.200.133.184" # IP publique de la salle (curl -s https://ifconfig.me)

# La politique Azure for Students n'autorise que certaines régions
# (francecentral refusée) ; denmarkeast est la seule qui propose Standard_B1s.
location = "denmarkeast"

# Clé publique du pipeline : ce n'est pas un secret
ssh_public_key = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIDGn9ct4DVdBSYUMOZ7DIOeGkgIYchWAxvSgS8hB4g2G pipeline-g2"

# Une seule VM en dev : l'abonnement est limité à 3 IP publiques par région, et prod en prend 2
machines = {
  data = ["app", "db"]
}
