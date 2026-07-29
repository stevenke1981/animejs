#!/usr/bin/env bash
# Install animejs skill for OpenCode, Codex, and Claude Code.
# Copies from this repo directory — no remote download required.
#
# Usage:
#   ./install.sh            # install to all supported agent paths
#   ./install.sh --dry-run  # show what would be copied without writing
#   ANIMEJS_INSTALL_ROOT=/tmp/animejs-skill-smoke ./install.sh

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_NAME="animejs"
INSTALL_ROOT="${ANIMEJS_INSTALL_ROOT:-${HOME:-}}"
DRY_RUN=false

if [[ -z "$INSTALL_ROOT" ]]; then
  echo "No install root is available. Set HOME or ANIMEJS_INSTALL_ROOT." >&2
  exit 1
fi

for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY_RUN=true ;;
    *) echo "Unknown option: $arg" >&2; exit 1 ;;
  esac
done

GREEN='\033[0;32m'
GRAY='\033[0;90m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

# Files to install (relative to SCRIPT_DIR)
FILES=(
  "SKILL.md"
  "references/api-reference.md"
  "references/examples.md"
  "agents/openai.yaml"
)

install_skill() {
  local target_dir="$1"
  local label="$2"

  if $DRY_RUN; then
    echo -e "${YELLOW}  [dry-run] ${label}${NC}"
    echo -e "${GRAY}    → ${target_dir}/${NC}"
    for f in "${FILES[@]}"; do
      echo -e "${GRAY}      ${f}${NC}"
    done
    return
  fi

  mkdir -p "$target_dir/references" "$target_dir/agents"
  for f in "${FILES[@]}"; do
    cp "$SCRIPT_DIR/$f" "$target_dir/$f"
  done

  echo -e "${GREEN}  ✓ ${label}${NC}"
  echo -e "${GRAY}    → ${target_dir}/${NC}"
}

validate_install() {
  local target_dir="$1"
  local label="$2"
  local ok=true

  for f in "${FILES[@]}"; do
    local src="$SCRIPT_DIR/$f"
    local dst="$target_dir/$f"
    if [[ ! -f "$dst" ]]; then
      echo -e "${RED}  ✗ MISSING: ${dst}${NC}" >&2
      ok=false
      continue
    fi
    local src_sum dst_sum
    src_sum="$(hash_file "$src")"
    dst_sum="$(hash_file "$dst")"
    if [[ "$src_sum" != "$dst_sum" ]]; then
      echo -e "${RED}  ✗ MISMATCH: ${dst}${NC}" >&2
      ok=false
    fi
  done

  if $ok; then
    echo -e "${GREEN}  ✓ validated: ${label}${NC}"
  else
    echo -e "${RED}  ✗ validation failed: ${label}${NC}" >&2
    return 1
  fi
}

hash_file() {
  local path="$1"
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$path" | awk '{print $1}'
  elif command -v shasum >/dev/null 2>&1; then
    shasum -a 256 "$path" | awk '{print $1}'
  else
    echo "Neither sha256sum nor shasum is available." >&2
    return 1
  fi
}

echo ""
if $DRY_RUN; then
  echo -e "${YELLOW}[dry-run] Would install animejs skill from: ${SCRIPT_DIR}${NC}"
else
  echo -e "${GRAY}Installing animejs skill from: ${SCRIPT_DIR}${NC}"
fi
echo ""

TARGETS=(
  "$INSTALL_ROOT/.claude/skills/$SKILL_NAME|Claude Code (~/.claude/skills/)"
  "$INSTALL_ROOT/.codex/skills/$SKILL_NAME|Codex (~/.codex/skills/)"
  "$INSTALL_ROOT/.agents/skills/$SKILL_NAME|OpenCode / Codex (~/.agents/skills/)"
  "$INSTALL_ROOT/.config/opencode/skills/$SKILL_NAME|OpenCode (~/.config/opencode/skills/)"
)

for entry in "${TARGETS[@]}"; do
  IFS='|' read -r dir label <<< "$entry"
  install_skill "$dir" "$label"
done

if ! $DRY_RUN; then
  echo ""
  echo -e "${GRAY}Validating installed files...${NC}"
  echo ""
  FAIL=0
  for entry in "${TARGETS[@]}"; do
    IFS='|' read -r dir label <<< "$entry"
    validate_install "$dir" "$label" || FAIL=1
  done

  echo ""
  if [[ $FAIL -eq 0 ]]; then
    echo -e "${GREEN}Done. Skill installed and validated at all supported agent paths.${NC}"
  else
    echo -e "${RED}Done with errors. See validation output above.${NC}" >&2
    exit 1
  fi
else
  echo ""
  echo -e "${YELLOW}[dry-run] No files were written.${NC}"
fi

echo ""
echo -e "${GRAY}Project-local install (optional):${NC}"
echo -e "${GRAY}  cp -r ${SCRIPT_DIR} .codex/skills/${SKILL_NAME}${NC}"
echo -e "${GRAY}  # or .agents/skills/ / .opencode/skills/ / .claude/skills/${SKILL_NAME}${NC}"
echo ""
