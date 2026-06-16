# 02 — CI/CD

> **Continuous Integration & Continuous Deployment** — automate everything.

---

## 📋 Topics Covered

### CI/CD Concepts
- Build → Test → Deploy pipeline
- Artifact management
- Environment promotion (dev → staging → prod)
- Rollback strategies

### GitHub Actions
- Workflows, jobs, steps
- Triggers (push, PR, schedule, webhook)
- Secrets management
- Self-hosted runners
- Reusable workflows & composite actions

### Deployment Strategies
- Blue-green deployment
- Rolling updates
- Canary releases

---

## 🏗️ Projects

### 1. CI Pipeline (`.github/workflows/ci.yml`)
Runs on every push and PR:
- Lint bash scripts with `shellcheck`
- Validate YAML syntax
- Markdown linting
- Basic smoke tests

### 2. Deploy to Homelab (`.github/workflows/deploy-homelab.yml`)
Triggered on push to `main`:
- SSH into homelab server
- Pull latest code
- Restart services with Docker Compose
- Send Telegram notification on success/failure

### 3. Deployment Script (`exercises/deploy-script.sh`)
Template deployment script with:
- Pre-deploy checks
- Backup current state
- Deploy new version
- Health check
- Rollback on failure

---

## 📚 Resources

- [GitHub Actions Docs](https://docs.github.com/en/actions)
- [Awesome Actions](https://github.com/sdras/awesome-actions)
- [CI/CD Guide — Atlassian](https://www.atlassian.com/continuous-delivery/ci-vs-ci-vs-cd)
