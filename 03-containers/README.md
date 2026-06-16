# 03 — Containers

> **Docker, Docker Compose, and Kubernetes** — package once, run anywhere.

---

## 📋 Topics Covered

### Docker
- Images, containers, layers
- Multi-stage builds
- Volumes, networks, healthchecks
- Docker registries
- Image scanning (Trivy)

### Docker Compose
- Multi-service orchestration
- Environment variables & secrets
- Dependencies & healthchecks
- Networking between services

### Kubernetes
- Pods, Deployments, Services
- ConfigMaps, Secrets
- Namespaces
- Helm charts (basics)

---

## 🏗️ Projects

### 1. Multi-stage Node.js App (`app/`)
Simple Express API with:
- Multi-stage Dockerfile (builder → production)
- Health check endpoint
- Graceful shutdown

### 2. Full Stack (`docker-compose.yml`)
Complete development stack:
- **Nginx** — reverse proxy
- **Node.js** — Express API
- **PostgreSQL** — database
- **Redis** — cache

All services include healthchecks, restart policies, and proper networking.

### 3. Kubernetes Manifests (`kubernetes/`)
Production-ready K8s configs:
- Deployment with rolling updates
- Service (ClusterIP)
- ConfigMap for environment
- Namespace isolation

---

## 📚 Resources

- [Docker Docs](https://docs.docker.com/)
- [Docker Compose Spec](https://docs.docker.com/compose/)
- [Kubernetes.io](https://kubernetes.io/docs/home/)
- [Helm Docs](https://helm.sh/docs/)
