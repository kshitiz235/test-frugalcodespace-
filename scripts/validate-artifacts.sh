#!/usr/bin/env bash
# validate-artifacts.sh
# Lightweight validation script for Frugal AI KB artifacts.
# Checks for placeholders, missing required sections, and broken internal links.
#
# Usage: bash scripts/validate-artifacts.sh [directory]
# Default directory: current working directory

set -euo pipefail

REPO_ROOT="${1:-.}"
ERRORS=0
WARNINGS=0

RED='\033[0;31m'
YELLOW='\033[0;33m'
GREEN='\033[0;32m'
NC='\033[0m' # No Color

error() {
  echo -e "${RED}ERROR:${NC} $1"
  ((ERRORS++))
}

warn() {
  echo -e "${YELLOW}WARN:${NC} $1"
  ((WARNINGS++))
}

ok() {
  echo -e "${GREEN}OK:${NC} $1"
}

echo "========================================="
echo "Frugal AI KB Artifact Validator"
echo "========================================="
echo ""

# --- Check 1: No placeholders ---
echo "--- Check 1: Placeholder scan ---"
PLACEHOLDER_PATTERNS=("TBD" "\.\.\." "\[TBD\]" "\[TODO\]")
for pattern in "${PLACEHOLDER_PATTERNS[@]}"; do
  matches=$(grep -rn "$pattern" "$REPO_ROOT"/{components,guides,playbooks,snippets} 2>/dev/null || true)
  if [ -n "$matches" ]; then
    while IFS= read -r line; do
      error "Placeholder found: $line"
    done <<< "$matches"
  fi
done
if [ $ERRORS -eq 0 ]; then
  ok "No placeholders found"
fi
echo ""

# --- Check 2: Guides must have Verification + Rollback ---
echo "--- Check 2: Guide required sections ---"
for file in "$REPO_ROOT"/guides/*.md; do
  [ "$(basename "$file")" = "README.md" ] && continue
  if ! grep -q "## Verification" "$file" 2>/dev/null; then
    error "$file: missing '## Verification' section"
  fi
  if ! grep -q "## Rollback" "$file" 2>/dev/null; then
    error "$file: missing '## Rollback' section"
  fi
  if ! grep -q "## Frugal Lens" "$file" 2>/dev/null; then
    warn "$file: missing '## Frugal Lens' section"
  fi
done
echo ""

# --- Check 3: Playbooks must have Trigger/Escalation/Rollback ---
echo "--- Check 3: Playbook required sections ---"
for file in "$REPO_ROOT"/playbooks/*.md; do
  [ "$(basename "$file")" = "README.md" ] && continue
  if ! grep -q "## Validation Gates\|## 15-Minute Fast Path" "$file" 2>/dev/null; then
    error "$file: missing validation or fast path section"
  fi
  if ! grep -q "## Escalate If" "$file" 2>/dev/null; then
    error "$file: missing '## Escalate If' section"
  fi
  if ! grep -q "## Rollback" "$file" 2>/dev/null; then
    error "$file: missing '## Rollback' section"
  fi
  if ! grep -q "## Notes (Frugal Lens)\|Frugal Lens" "$file" 2>/dev/null; then
    warn "$file: missing Frugal Lens section"
  fi
done
echo ""

# --- Check 4: Components should have environment fit ---
echo "--- Check 4: Component environment fit ---"
for dir in "$REPO_ROOT"/components/software "$REPO_ROOT"/components/hardware; do
  for file in "$dir"/*.md; do
    [ "$(basename "$file")" = "README.md" ] && continue
    if ! grep -q "Development:\|Best fit" "$file" 2>/dev/null; then
      warn "$file: missing environment fit ratings"
    fi
  done
done
echo ""

# --- Check 5: Internal markdown links resolve ---
echo "--- Check 5: Internal link validation ---"
for file in $(find "$REPO_ROOT"/{components,guides,playbooks,snippets} -name "*.md" 2>/dev/null); do
  # Extract relative markdown links like [text](../path/to/file.md)
  links=$(grep -oP '\[.*?\]\(\K[^)]+' "$file" 2>/dev/null | grep -v '^http' || true)
  if [ -n "$links" ]; then
    filedir=$(dirname "$file")
    while IFS= read -r link; do
      # Remove anchor fragments
      link_path="${link%%#*}"
      resolved="$filedir/$link_path"
      if [ ! -f "$resolved" ]; then
        error "$file: broken link -> $link (resolved: $resolved)"
      fi
    done <<< "$links"
  fi
done
echo ""

# --- Check 6: Skills have required YAML frontmatter ---
echo "--- Check 6: Skill YAML frontmatter ---"
for file in "$REPO_ROOT"/.skills/*/SKILL.md; do
  if ! head -1 "$file" | grep -q "^---$" 2>/dev/null; then
    error "$file: missing YAML frontmatter"
  fi
  if ! grep -q "^name:" "$file" 2>/dev/null; then
    error "$file: missing 'name' in frontmatter"
  fi
  if ! grep -q "^description:" "$file" 2>/dev/null; then
    error "$file: missing 'description' in frontmatter"
  fi
done
echo ""

# --- Summary ---
echo "========================================="
echo "Validation complete"
echo -e "Errors:   ${RED}$ERRORS${NC}"
echo -e "Warnings: ${YELLOW}$WARNINGS${NC}"
echo "========================================="

if [ $ERRORS -gt 0 ]; then
  exit 1
fi
exit 0
