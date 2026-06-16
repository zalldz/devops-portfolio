# 06 — Security

> **Security hardening, secrets management, and vulnerability scanning.**

---

## 📋 Topics Covered

### System Hardening
- Firewall (ufw/iptables)
- SSH hardening
- Fail2ban
- Password policies
- Sudoers configuration
- Security audit scripts

### Secrets Management
- HashiCorp Vault
- Environment variables vs. secret files
- Ansible Vault
- Docker secrets

### Container Security
- Image scanning (Trivy)
- Non-root containers
- Read-only filesystems
- Falco (runtime security)

### SSL/TLS
- Let's Encrypt / certbot
- Certificate management
- HTTPS everywhere

---

## 🏗️ Projects

### 1. Security Audit Script (`exercises/security-audit.sh`)
Checks open ports, firewall, SSH config, password policy, sudoers.

### 2. Fail2ban Setup (`exercises/fail2ban-setup.sh`)
Configures fail2ban for SSH brute-force protection.

### 3. HashiCorp Vault (`docker-compose.vault.yml`)
Dev-mode Vault for secrets management experiments.

### 4. Security Documentation
- Let's Encrypt setup (certbot commands)
- Trivy container scanning workflow
- .env security template

---

## 📚 Resources

- [CIS Benchmarks](https://www.cisecurity.org/cis-benchmarks)
- [OWASP Top 10](https://owasp.org/www-project-top-ten/)
- [Vault Docs](https://developer.hashicorp.com/vault/docs)
- [Trivy Docs](https://aquasecurity.github.io/trivy/)
