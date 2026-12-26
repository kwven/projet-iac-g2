#!/usr/bin/env bash
# Écrit ansible/inventories/<env>/hosts.yml à partir des sorties Terraform de terraform/envs/<env>.
# À lancer depuis la racine du dépôt. Usage : bash scripts/generer-inventaire.sh <dev|prod>
set -euo pipefail

ENV="${1:?Usage : $0 <dev|prod>}"
case "$ENV" in
  dev | prod) ;;
  *) echo "Usage : $0 <dev|prod>" >&2; exit 1 ;;
esac

IP="$(terraform -chdir="terraform/envs/${ENV}" output -raw public_ip)"
HOTE="vm-${ENV}"
FICHIER="ansible/inventories/${ENV}/hosts.yml"

cat > "$FICHIER" <<FIN
all:
  vars:
    ansible_ssh_common_args: "-o StrictHostKeyChecking=accept-new"
  hosts:
    ${HOTE}:
      ansible_host: ${IP}
      ansible_user: azureuser
  children:
    db:
      hosts:
        ${HOTE}:
    app:
      hosts:
        ${HOTE}:
FIN

echo "Inventaire écrit : ${HOTE} -> ${IP}"
