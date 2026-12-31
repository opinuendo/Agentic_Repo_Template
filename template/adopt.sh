#!/usr/bin/env bash
# Non-destructively copies the reusable template scaffold into an existing repo (ADR-0009).
# Usage:  bash <path-to-template>/template/adopt.sh <path-to-existing-repo>
# Never overwrites existing files; lists any conflicting files so you or your agent can merge them.
set -euo pipefail

TEMPLATE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TEMPLATE_REPO="opinuendo/agentic_repo_template"

die() { echo "adopt: $*" >&2; exit 1; }

[ $# -eq 1 ] || die "usage: bash template/adopt.sh <path-to-existing-repo>"
[ -d "$1" ] || die "target directory does not exist: $1"

TARGET_DIR="$(cd "$1" && pwd)"
[ "$TARGET_DIR" != "$TEMPLATE_DIR" ] || die "target cannot be the template repo itself."

# Refuse to run against the template repo itself unless CI is testing.
origin=$(git -C "$TARGET_DIR" remote get-url origin 2>/dev/null || true)
origin=$(printf '%s' "$origin" | tr '[:upper:]' '[:lower:]')
case "$origin" in
  */"$TEMPLATE_REPO" | */"$TEMPLATE_REPO".git | *:"$TEMPLATE_REPO" | *:"$TEMPLATE_REPO".git)
    [ "${TEMPLATE_ADOPT_TEST:-}" = "1" ] || die "target is the template repo itself." ;;
esac

# Refuse to mix adoption with uncommitted work in a git repo, unless CI is testing.
if git -C "$TARGET_DIR" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  if [ -n "$(git -C "$TARGET_DIR" status --porcelain 2>/dev/null)" ] && [ "${TEMPLATE_ADOPT_TEST:-}" != "1" ]; then
    die "target repo has uncommitted changes. Commit or stash them first."
  fi
fi

copied=()
skipped=()

copy_if_missing() {
  local rel="$1"
  local src="$TEMPLATE_DIR/$rel"
  local dst="$TARGET_DIR/$rel"
  if [ -e "$dst" ]; then
    skipped+=("$rel")
  else
    mkdir -p "$(dirname "$dst")"
    cp "$src" "$dst"
    copied+=("$rel")
  fi
}

was_copied() {
  local rel="$1"
  local item
  for item in "${copied[@]+"${copied[@]}"}"; do
    [ "$item" = "$rel" ] && return 0
  done
  return 1
}

# 1. Root scaffold files (never touch existing README.md or LICENSE)
root_files=(
  AGENTS.md
  AGENTS_collaboration.md
  AGENTS_delegation.md
  AGENTS_security.md
  AGENTS_teaching.md
  CLAUDE.md
  GEMINI.md
  CONTRIBUTING.md
  SECURITY.md
  STARTING_POINT.md
  .editorconfig
)
for f in "${root_files[@]}"; do
  [ -f "$TEMPLATE_DIR/$f" ] && copy_if_missing "$f"
done

# 2. Scaffold directories (skip template-only files)
for dir in .claude .cursor .github docs; do
  [ -d "$TEMPLATE_DIR/$dir" ] || continue
  while IFS= read -r src; do
    rel="${src#"$TEMPLATE_DIR"/}"
    case "$rel" in
      .github/workflows/template-check.yml | docs/proposals/2026-11-22-teaching-security-and-github.md)
        continue ;;
    esac
    copy_if_missing "$rel"
  done < <(find "$TEMPLATE_DIR/$dir" -type f | sort)
done

# 3. Safely merge .gitignore (append only missing patterns)
if [ ! -e "$TARGET_DIR/.gitignore" ]; then
  cp "$TEMPLATE_DIR/.gitignore" "$TARGET_DIR/.gitignore"
  copied+=(".gitignore")
else
  missing_ignores=()
  while IFS= read -r line; do
    [ -z "$line" ] && continue
    case "$line" in \#*) continue ;; esac
    if ! grep -Fxq "$line" "$TARGET_DIR/.gitignore"; then
      missing_ignores+=("$line")
    fi
  done < "$TEMPLATE_DIR/.gitignore"
  if [ "${#missing_ignores[@]}" -gt 0 ]; then
    {
      echo ""
      echo "# Added by Agentic Repo Template (ADR-0003, ADR-0006)"
      printf '%s\n' "${missing_ignores[@]}"
    } >> "$TARGET_DIR/.gitignore"
    echo "Appended ${#missing_ignores[@]} missing patterns to existing .gitignore."
  fi
fi

# 4. Clean template-only references ONLY in files copied by this script
if was_copied "docs/proposals/README.md"; then
  perl -pi -e 's/^\| \[2026-11-22 teaching, security and GitHub\].*$/| *None yet* | | |/' "$TARGET_DIR/docs/proposals/README.md"
fi
for f in "${copied[@]+"${copied[@]}"}"; do
  case "$f" in
    docs/adr/ADR-*.md)
      perl -ni -e 'print unless /^- \[Proposal: teaching, dependency security, and GitHub\]/' "$TARGET_DIR/$f" ;;
  esac
done
if was_copied ".github/README.md"; then
  perl -ni -e 'print unless /template-check\.yml/' "$TARGET_DIR/.github/README.md"
fi
if was_copied "STARTING_POINT.md"; then
  perl -ni -e 'print unless /template only:/' "$TARGET_DIR/STARTING_POINT.md"
  perl -pi -e 's/├── secret-scanning\.yml/└── secret-scanning.yml/' "$TARGET_DIR/STARTING_POINT.md"
fi
if was_copied "docs/next-steps.md"; then
  today=$(date +%Y-%m-%d)
  perl -pi -e "s/^- <YYYY-MM-DD: decision, with its ADR number>\$/- $today: adopted the Agentic Repo Template into an existing repo; starter ADRs ADR-0001 to ADR-0009 await review (ADR-0009)/" "$TARGET_DIR/docs/next-steps.md"
fi

echo
echo "Copied ${#copied[@]} files into $TARGET_DIR."
if [ "${#skipped[@]}" -gt 0 ]; then
  echo
  echo "Skipped ${#skipped[@]} existing files (not overwritten — review and merge manually or with your agent):"
  printf '  - %s\n' "${skipped[@]}"
fi

echo
echo "Next: follow 'Adopting into an existing repo' in STARTING_POINT.md."
