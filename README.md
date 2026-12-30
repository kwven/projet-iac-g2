# TP4 : pipeline CI/CD et sécurité (groupe g2, Azure)

Ce dossier est la racine du dépôt du projet : `terraform/`, `ansible/`, `scripts/`, `.github/workflows/`.

| Workflow | Déclencheur | Contenu |
| --- | --- | --- |
| `verifications.yml` | Pull request vers `main` | fmt, validate, tflint, ansible-lint, Checkov, puis plans de dev et prod |
| `deploiement.yml` | Fusion dans `main` | dev, plan de prod, puis prod après approbation |
| `derive.yml` | Chaque matin de semaine, ou à la main | Plan de prod, en échec s'il y a une dérive |

## Choix

- Environnements : `dev` (`tp2-g2`, 10.0.0.0/16) et `prod` (`tp2-g2-prod`, 10.2.0.0/16), chacun avec son état et son `vault.yml`.
- **CKV_AZURE_50** : extensions de VM interdites. **CKV_AZURE_119** : exception justifiée dans le code, l'IP publique est voulue.
- Actions épinglées par SHA, suivies par Dependabot ; `id-token: write` seulement dans les jobs qui appellent Azure.
- Région `denmarkeast` : `francecentral` est refusée par l'abonnement Azure for Students.

## Approuver la production

La personne qui fusionne lance le déploiement et ne peut donc pas l'approuver (Prevent self-review).
Le propriétaire du dépôt fusionne, l'autre membre approuve : Actions, Déploiement, Review deployments.

## Mise en place (une fois)

Le dépôt GitHub doit exister et être public. `<compte>/<depot>` est à remplacer.

```bash
bash scripts/creer-identite-pipeline.sh g2 <compte>/<depot> sttfstateg219485 denmarkeast

gh variable set AZURE_CLIENT_ID --body "<clientId affiché par le script>"
gh variable set AZURE_TENANT_ID --body "$(az account show --query tenantId -o tsv)"
gh variable set AZURE_SUBSCRIPTION_ID --body "$(az account show --query id -o tsv)"

# Après avoir créé les environnements dev et prod dans Settings
for E in dev prod; do
  gh secret set SSH_PRIVATE_KEY --env $E < ~/.ssh/pipeline-g2
  gh secret set VAULT_PASSWORD --env $E < ~/.vault_pass_tp3
done

```

Dans Settings : `prod` avec Required reviewers (un autre membre) et Prevent self-review ;
`dev` et `prod` déployés depuis `main` seulement ; `main` protégée.

## Fin de séance

```bash
export ARM_SUBSCRIPTION_ID=$(az account show --query id -o tsv)
for E in dev prod; do
  terraform -chdir=terraform/envs/$E init
  terraform -chdir=terraform/envs/$E destroy   # garder rg-tfstate-g2
done
```
