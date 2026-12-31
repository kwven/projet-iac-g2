# Projet IaC : plateforme data sur Azure (groupe g2)

Une petite plateforme data créée et configurée entièrement par du code : une base PostgreSQL et un
tableau de bord Streamlit, dans deux environnements, `dev` et `prod`. Terraform crée les machines,
Ansible les configure, GitHub Actions déploie. Aucune commande manuelle n'est nécessaire.

Membres : Ahmed Lamrani, Taha El Bekkali, Yassine El Khal, Abderahmane Chahiri.

## Architecture

```mermaid
flowchart LR
  GH[GitHub Actions<br/>Terraform puis Ansible]
  ETAT[(État Terraform<br/>une clé par environnement)]
  POSTE[Poste du groupe<br/>navigateur et tunnel SSH]
  subgraph dev [dev, 10.0.0.0/16]
    D[VM data<br/>Streamlit et PostgreSQL]
  end
  subgraph prod [prod, 10.2.0.0/16]
    A[VM app<br/>Streamlit] -- 5432 --> B[(VM db<br/>PostgreSQL)]
  end
  GH --> ETAT
  GH -- SSH --> dev
  GH -- SSH --> prod
  POSTE -- SSH 22 --> dev
  POSTE -- SSH 22 --> prod
```

| VM | Rôles Ansible | Contenu |
| --- | --- | --- |
| `vm-projet-g2-prod-app` | `common`, `app` | Tableau de bord Streamlit |
| `vm-projet-g2-prod-db` | `common`, `postgres` | Base PostgreSQL et ses 300 mesures |
| `vm-projet-g2-dev-data` | `common`, `postgres`, `app` | Les deux sur une seule VM |

dev tient sur une VM parce que l'abonnement Azure for Students est limité à 3 IP publiques par région.

| Port | Ouvert à |
| --- | --- |
| 22 (SSH) | L'adresse `allowed_ssh_ip`, et le runner GitHub le temps d'un déploiement |
| 5432 (PostgreSQL) | La VM application du même environnement, et personne d'autre |
| 8501 (Streamlit) | La VM elle-même ; on y accède par un tunnel SSH |

## Prérequis

- Un abonnement Azure et, sur le poste : Terraform 1.6 ou plus, ansible-core 2.21, `az`, `gh`, `jq`.
- Le stockage de l'état (`rg-tfstate-g2`) et l'identité du pipeline, créée une fois par
  `bash scripts/creer-identite-pipeline.sh g2 <compte>/<depot> <compte de stockage> denmarkeast`.
- Région `denmarkeast` : `francecentral` est refusée par notre abonnement.

| Nom dans GitHub | Type | Contenu |
| --- | --- | --- |
| `AZURE_CLIENT_ID`, `AZURE_TENANT_ID`, `AZURE_SUBSCRIPTION_ID` | Variables du dépôt | Identifiants, sans mot de passe (OIDC) |
| `SSH_PRIVATE_KEY` | Secret de `dev` et de `prod` | Clé SSH du pipeline |
| `VAULT_PASSWORD` | Secret de `dev` et de `prod` | Mot de passe d'Ansible Vault |

Dans Settings, l'environnement `prod` demande l'approbation d'un autre membre et `main` n'accepte que
des pull requests dont les vérifications sont au vert.

## Créer les VM

| Module | Rôle |
| --- | --- |
| `terraform/modules/network` | Groupe de ressources, réseau, sous-réseau, pare-feu (NSG) |
| `terraform/modules/vm` | IP publique, carte réseau, VM ; appelé une fois par entrée de `machines` |

`terraform/envs/dev` et `terraform/envs/prod` appellent les mêmes modules. Seuls changent
`terraform.tfvars` (nom, préfixe, plage d'adresses, `machines`) et la clé d'état dans `backend.tf`.
L'état est dans un compte de stockage Azure, qui le verrouille pendant chaque `apply`.

`machines` donne les VM et leurs groupes Ansible. `scripts/generer-inventaire.sh` s'en sert pour écrire
`ansible/inventories/<env>/hosts.yml`, jamais enregistré dans le dépôt.

## Fonctionnement des pipelines

| Moment | Workflow | Ce qui se passe |
| --- | --- | --- |
| Pull request | `verifications.yml` | fmt, validate, tflint, ansible-lint et Checkov, puis plans de dev et de prod |
| Fusion dans `main` | `deploiement.yml` | dev est déployé et testé, puis le plan de prod est affiché |
| Approbation | `deploiement.yml` | Le plan lu est appliqué tel quel à prod, puis testé |
| À la main ou chaque matin | `derive.yml` | Plan de prod, en échec si le réel s'écarte du code |

Après Terraform, `scripts/configurer.sh` ouvre SSH au runner, écrit l'inventaire, lance Ansible, vérifie
que l'application joint la base, fait le test de fumée, puis referme SSH.

La personne qui lance le déploiement en fusionnant ne peut pas approuver prod.

## Utiliser et détruire

**Ouvrir le tableau de bord**, depuis l'adresse `allowed_ssh_ip` :

```bash
az login
export ARM_SUBSCRIPTION_ID=$(az account show --query id -o tsv)
terraform -chdir=terraform/envs/prod init
terraform -chdir=terraform/envs/prod output machines        # IP publique de la VM app
ssh -L 8501:localhost:8501 <votre compte>@<IP publique>     # puis http://localhost:8501
```

`<votre compte>` figure dans `common_admins`, avec sa clé publique dans `ansible/files/cles/`.
Depuis une autre adresse, changer `allowed_ssh_ip` par une pull request.

**Lancer un déploiement** : fusionner une pull request, ou Actions, Déploiement, Re-run all jobs.

**Supprimer les ressources** : prod, puis dev, puis arrêter les workflows.

```bash
terraform -chdir=terraform/envs/prod destroy
terraform -chdir=terraform/envs/dev init
terraform -chdir=terraform/envs/dev destroy
gh workflow disable deploiement.yml
gh workflow disable derive.yml
```
