# 04 — Infrastructure as Code

> **Ansible & Terraform** — define your infrastructure in code, not clicks.

---

## 📋 Topics Covered

### Ansible
- Inventory management
- Playbooks and roles
- Idempotent operations
- Variables, facts, templates
- Ansible Vault for secrets

### Terraform
- HCL syntax
- Providers and resources
- State management
- Modules and workspaces
- Plan → Apply workflow

---

## 🏗️ Projects

### 1. Ansible Playbooks (`ansible/`)
- **playbook-setup-docker.yml** — Install Docker on Ubuntu
- **playbook-setup-monitoring.yml** — Install node_exporter
- **inventory.ini** — Sample inventory
- **ansible.cfg** — Configuration

### 2. Terraform Configs (`terraform/`)
- **main.tf** — AWS VPC + EC2 (or generic provider)
- **variables.tf** — Input variables
- **outputs.tf** — Output values

---

## 📚 Resources

- [Ansible Docs](https://docs.ansible.com/)
- [Terraform Docs](https://developer.hashicorp.com/terraform/docs)
- [Ansible for DevOps](https://www.ansiblefordevops.com/) — Free book
