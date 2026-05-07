#!/bin/bash
# setup.sh — Clone dependencies and configure the eval workspace
#
# Run once after cloning osac-bugfix-eval:
#   git clone <osac-bugfix-eval-repo>
#   cd osac-bugfix-eval
#   ./setup.sh
#
# Dependencies cloned into deps/:
#   deps/osac-workspace  — CLAUDE.md, .planning/codebase/*.md, component repos
#   deps/ai-workflows    — bugfix skill

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEPS_DIR="$SCRIPT_DIR/deps"

echo "=== Setting up osac-bugfix-eval ==="

# --- Clone dependencies ---

mkdir -p "$DEPS_DIR"

if [ ! -d "$DEPS_DIR/osac-workspace" ]; then
    echo "Cloning osac-workspace..."
    git clone --quiet https://github.com/osac-project/osac-workspace.git "$DEPS_DIR/osac-workspace"
else
    echo "osac-workspace already present"
fi

if [ ! -d "$DEPS_DIR/ai-workflows" ]; then
    echo "Cloning ai-workflows..."
    git clone --quiet https://github.com/flightctl/ai-workflows.git "$DEPS_DIR/ai-workflows"
else
    echo "ai-workflows already present"
fi

# --- Create symlinks in workspace-template ---

TMPL="$SCRIPT_DIR/workspace-template"

# CLAUDE.md from osac-workspace
ln -sf "$DEPS_DIR/osac-workspace/CLAUDE.md" "$TMPL/CLAUDE.md"

# .planning/codebase/*.md from osac-workspace
mkdir -p "$TMPL/.planning/codebase"
for f in "$DEPS_DIR/osac-workspace/.planning/codebase/"*.md; do
    name=$(basename "$f")
    ln -sf "$f" "$TMPL/.planning/codebase/$name"
done

# bugfix skill from ai-workflows
mkdir -p "$TMPL/.claude/skills"
ln -sf "$DEPS_DIR/ai-workflows/bugfix" "$TMPL/.claude/skills/bugfix"

# --- Verify ---

echo ""
echo "=== Verification ==="
echo "CLAUDE.md:    $(readlink "$TMPL/CLAUDE.md")"
echo "Skills:       $(ls "$TMPL/.claude/skills/")"
echo "Codebase docs: $(ls "$TMPL/.planning/codebase/" | wc -l) files"
echo ""
echo "Setup complete. Run an eval with:"
echo "  bash run-eval.sh --case MGMT-23654-securitygroup-unknown-type"
