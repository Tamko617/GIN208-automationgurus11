#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

echo "==> [1/4] Terraform apply"
( cd terraform && terraform init && terraform apply -auto-approve )

echo "==> [2/4] Attente de la connectivité SSH (frontend + streamer)"
cd ansible
#source ~/Myfiles/Lab-Ansible/ansible-venv/bin/activate
until ansible all -m ping &>/dev/null; do sleep 5; echo "   ...SSH pas encore prêt"; done

echo "==> [3/4] Attente de l'egress NAT sur le streamer"
until ansible streamers -m uri -a "url=https://archive.ubuntu.com timeout=5" &>/dev/null; do
  sleep 5; echo "   ...NAT pas encore opérationnel"
done

echo "==> [4/4] Déploiement applicatif complet"
ansible-playbook site.yml

echo "==> Terminé. Stack en ligne."
