#!/usr/bin/env bash
# Écrit ansible/inventories/<env>/hosts.yml à partir des sorties Terraform de terraform/envs/<env>.
# À lancer depuis la racine du dépôt. Usage : bash scripts/generer-inventaire.sh <dev|prod>
set -euo pipefail

ENV="${1:?Usage : $0 <dev|prod>}"
case "$ENV" in
  dev | prod) ;;
  *) echo "Usage : $0 <dev|prod>" >&2; exit 1 ;;
esac

FICHIER="ansible/inventories/${ENV}/hosts.yml"
MACHINES="$(terraform -chdir="terraform/envs/${ENV}" output -json machines)"

# Un hôte par VM, puis un groupe Ansible par nom trouvé dans « groupes »
jq -r '
  "all:",
  "  vars:",
  "    ansible_ssh_common_args: \"-o StrictHostKeyChecking=accept-new\"",
  "    ansible_user: azureuser",
  "  hosts:",
  (to_entries[] |
    "    \(.key):",
    "      ansible_host: \(.value.public_ip)",
    "      private_ip: \(.value.private_ip)"),
  "  children:",
  (. as $m | [.[].groupes[]] | unique[] | . as $g |
    "    \($g):",
    "      hosts:",
    ($m | to_entries[] | select(.value.groupes | index($g)) | "        \(.key):"))
' <<< "$MACHINES" > "$FICHIER"

echo "Inventaire écrit dans ${FICHIER} :"
jq -r 'to_entries[] | "  \(.key) -> \(.value.public_ip) (\(.value.groupes | join(", ")))"' <<< "$MACHINES"
