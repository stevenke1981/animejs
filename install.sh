#!/usr/bin/env bash
# Install animejs skill for OpenCode, Codex, and Claude Code.
# Copies from this repo directory — no remote download required.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_NAME="animejs"

GREEN='\033[0;32m'
GRAY='\033[0;90m'
YELLOW='\033[1;33m'
NC='\033[0m'

install_skill() {
  local target_dir="$1"
  local label="$2"

  mkdir -p "$target_dir/references"
  cp "$SCRIPT_DIR/SKILL.md" "$target_dir/SKILL.md"
  cp "$SCRIPT_DIR/references/api-reference.md" "$target_dir/references/api-reference.md"
  cp "$SCRIPT_DIR/references/examples.md" "$target_dir/references/examples.md"

  echo -e "${GREEN}  ✓ ${label}${NC}"
  echo -e "${GRAY}    → ${target_dir}/${NC}"
}

echo ""
echo -e "${GRAY}Installing animejs skill from: ${SCRIPT_DIR}${NC}"
echo ""

# Claude Code
install_skill "$HOME/.claude/skills/$SKILL_NAME" "Claude Code (~/.claude/skills/)"

# Codex (native path)
install_skill "$HOME/.codex/skills/$SKILL_NAME" "Codex (~/.codex/skills/)"

# OpenCode + Codex (shared .agents path)
install_skill "$HOME/.agents/skills/$SKILL_NAME" "OpenCode / Codex (~/.agents/skills/)"

# OpenCode native path
install_skill "$HOME/.config/opencode/skills/$SKILL_NAME" "OpenCode (~/.config/opencode/skills/)"

echo ""
echo -e "${GREEN}Done. Skill installed to all supported agent paths.${NC}"
echo ""
echo -e "${GRAY}Project-local install (optional):${NC}"
echo -e "${GRAY}  cp -r ${SCRIPT_DIR} .codex/skills/${SKILL_NAME}${NC}"
echo -e "${GRAY}  # or .agents/skills/ / .opencode/skills/ / .claude/skills/${SKILL_NAME}${NC}"
echo ""