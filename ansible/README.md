# Virasa Ansible Automation (WSL Ubuntu Control Node)

Automates server provisioning, Docker installation, Nginx reverse proxy setup, Virasa application deployment, and Nagios NRPE agent configuration on AWS EC2.

## Prerequisites (WSL Ubuntu)

1. Copy your SSH private key into WSL Ubuntu with strict permissions:
   ```bash
   cp /mnt/c/Users/sachi/.ssh/id_ed25519 ~/.ssh/id_ed25519
   chmod 600 ~/.ssh/id_ed25519
   ```
2. Create an encrypted Ansible Vault file for sensitive variables:
   ```bash
   cd /mnt/d/PROJECTS@/Virasa/Virsa/ansible
   cp group_vars/vault.yml.example group_vars/vault.yml
   ansible-vault encrypt group_vars/vault.yml
   ```
3. Populate `inventory/hosts.ini` with the public and private IP addresses from `terraform output`.

## Execution Order (Phase 7)

```bash
cd /mnt/d/PROJECTS@/Virasa/Virsa/ansible

# 1. Test SSH connectivity
ansible all -m ping

# 2. Dry-run check mode (example)
ansible-playbook playbooks/setup_servers.yml --check

# 3. Run playbooks
ansible-playbook playbooks/setup_servers.yml
ansible-playbook playbooks/install_docker.yml
ansible-playbook playbooks/deploy_virasa.yml
ansible-playbook playbooks/configure_nginx.yml
ansible-playbook playbooks/install_nagios_agent.yml
ansible-playbook playbooks/install_nagios_server.yml
```
