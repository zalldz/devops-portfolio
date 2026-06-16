# 01 — Foundation

> **Networking, Git, and Bash scripting** — the bedrock of DevOps.

---

## 📋 Topics Covered

### Networking
- **DNS** — Resolution, record types (A, AAAA, CNAME, MX), `dig`/`nslookup`
- **HTTP/HTTPS** — Request/response cycle, status codes, headers, `curl`
- **SSL/TLS** — Certificate chains, expiry checking, Let's Encrypt
- **TCP/IP** — OSI model, subnetting, routing, `netstat`/`ss`
- **Firewall** — `ufw`, `iptables`, port management

### Git Deep Dive
- Branching strategies (GitFlow, trunk-based)
- Merging vs. rebasing
- Interactive rebase, cherry-pick
- Hooks, `.gitattributes`, `.gitignore`
- Signed commits (GPG)

### Bash Scripting
- Variables, conditionals, loops
- Functions, exit codes, `set -euo pipefail`
- Text processing (`awk`, `sed`, `jq`)
- Cron jobs and automation

---

## 🏗️ Projects

### 1. Network Checker (`exercises/networking-check.sh`)
Checks DNS resolution, HTTP response, SSL certificate expiry, and open ports.

```bash
./exercises/networking-check.sh example.com
```

### 2. Git Workflow Demo (`exercises/git-workflow.sh`)
Safely demonstrates branching, merging, and rebasing in a temporary repository.

```bash
./exercises/git-workflow.sh
```

### 3. System Info Collector (`exercises/system-info.sh`)
Gathers system information (CPU, memory, disk, network) and outputs as JSON.

```bash
./exercises/system-info.sh
```

---

## 📚 Resources

- [Linux Journey](https://linuxjourney.com/) — Free Linux fundamentals
- [Pro Git Book](https://git-scm.com/book/en/v2) — The definitive Git reference
- [Bash Guide for Beginners](https://tldp.org/LDP/Bash-Beginners-Guide/html/) — TLDP Bash guide
- [HTTP Status Codes](https://httpstatuses.com/) — Quick reference
- [SSL Labs](https://www.ssllabs.com/ssltest/) — SSL/TLS testing
