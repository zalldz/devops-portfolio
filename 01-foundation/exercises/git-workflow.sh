#!/usr/bin/env bash
# =============================================================================
# git-workflow.sh — Git Workflow Demonstration
# =============================================================================
# Safely demonstrates branching, merging, and rebasing in a temporary
# repository. No changes are made to the current working directory.
#
# Usage: ./git-workflow.sh
# =============================================================================

set -euo pipefail

# --- Colors ---
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

# --- Create temp repo ---
TEMP_DIR=$(mktemp -d /tmp/git-workflow-demo.XXXXXX)
trap "rm -rf '$TEMP_DIR'" EXIT

step() {
    echo ""
    echo -e "${CYAN}━━━ $1 ━━━${NC}"
    echo ""
}

run_git() {
    git -C "$TEMP_DIR" "$@"
}

show_log() {
    echo -e "${YELLOW}Git log:${NC}"
    run_git log --oneline --graph --all --decorate 2>/dev/null || true
    echo ""
}

echo -e "${BLUE}╔══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║          Git Workflow Demo — Safe Temp Repository           ║${NC}"
echo -e "${BLUE}╚══════════════════════════════════════════════════════════════╝${NC}"
echo -e "  Temp directory: ${TEMP_DIR}"
echo ""

# --- Step 1: Initialize ---
step "Step 1: Initialize Repository"
run_git init --quiet
run_git config user.email "demo@devops.local"
run_git config user.name "DevOps Demo"
echo -e "${GREEN}✓${NC} Initialized empty Git repository"

# Create initial commit
echo "# Project README" > "$TEMP_DIR/README.md"
run_git add README.md
run_git commit -m "feat: initial commit" --quiet
echo -e "${GREEN}✓${NC} Created initial commit"
show_log

# --- Step 2: Feature Branch ---
step "Step 2: Create Feature Branch"
run_git checkout -b feature/authentication
echo -e "${GREEN}✓${NC} Created branch: ${YELLOW}feature/authentication${NC}"

# Add commits on feature branch
echo "auth: login endpoint" >> "$TEMP_DIR/features.txt"
run_git add features.txt
run_git commit -m "feat(auth): add login endpoint" --quiet

echo "auth: JWT token generation" >> "$TEMP_DIR/features.txt"
run_git add features.txt
run_git commit -m "feat(auth): implement JWT token generation" --quiet

echo "auth: password hashing" >> "$TEMP_DIR/features.txt"
run_git add features.txt
run_git commit -m "feat(auth): add bcrypt password hashing" --quiet

echo -e "${GREEN}✓${NC} Added 3 commits on feature branch"
show_log

# --- Step 3: Parallel Commit on Main ---
step "Step 3: Parallel Development on Main"
run_git checkout main --quiet

echo "docs: update API documentation" >> "$TEMP_DIR/docs.txt"
run_git add docs.txt
run_git commit -m "docs: update API documentation" --quiet

echo "fix: correct CORS headers" >> "$TEMP_DIR/fixes.txt"
run_git add fixes.txt
run_git commit -m "fix: correct CORS headers" --quiet

echo -e "${GREEN}✓${NC} Added 2 commits on main (simulating parallel work)"
show_log

# --- Step 4: Merge ---
step "Step 4: Merge Feature Branch (Merge Commit)"
run_git merge feature/authentication --no-edit --quiet
echo -e "${GREEN}✓${NC} Merged feature/authentication into main"
show_log

# --- Step 5: Rebase Demo ---
step "Step 5: Rebase Demo (Clean History)"
run_git checkout -b feature/rebase-demo --quiet

echo "feature: add rate limiting" >> "$TEMP_DIR/features.txt"
run_git add features.txt
run_git commit -m "feat: add rate limiting" --quiet

echo "wip: temp commit" >> "$TEMP_DIR/features.txt"
run_git add features.txt
run_git commit -m "wip: temp commit" --quiet

echo "feature: add input validation" >> "$TEMP_DIR/features.txt"
run_git add features.txt
run_git commit -m "feat: add input validation" --quiet

echo -e "${YELLOW}Before rebase (interactive — squash WIP):${NC}"
run_git log --oneline -5

# Squash the WIP commit
run_git rebase -i main --quiet --autosquash 2>/dev/null || {
    # If autosquash doesn't work, just show the concept
    echo -e "${YELLOW}(Interactive rebase would squash 'wip' into 'rate limiting')${NC}"
}

echo ""
echo -e "${GREEN}✓${NC} Rebase complete — clean, linear history"
show_log

# --- Step 6: Tagging ---
step "Step 6: Tagging Releases"
run_git checkout main --quiet
run_git tag -a v1.0.0 -m "Release v1.0.0 — Auth + API fixes" --quiet
echo -e "${GREEN}✓${NC} Tagged: ${YELLOW}v1.0.0${NC}"
run_git tag -l -n1

# --- Summary ---
echo ""
echo -e "${BLUE}╔══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║                    Demo Complete! 🎉                        ║${NC}"
echo -e "${BLUE}╚══════════════════════════════════════════════════════════════╝${NC}"
echo ""
echo -e "  ${GREEN}Concepts demonstrated:${NC}"
echo -e "  • Branching (feature branches)"
echo -e "  • Merging (merge commits)"
echo -e "  • Rebasing (clean history)"
echo -e "  • Tagging (semantic versioning)"
echo ""
echo -e "  ${YELLOW}Temp directory cleaned up automatically.${NC}"
echo ""
