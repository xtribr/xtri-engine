#!/usr/bin/env bash
# auto-index-brain.sh — Regenerates brain/index.md when brain/ files change.
# Portable across GNU/Linux (VPS) and BSD/macOS (Mac mini M6).
# Usage: auto-index-brain.sh [brain_dir]
# Emits bare wikilinks — no LLM-generated descriptions.

# Drain stdin safely when invoked as a hook
if [ ! -t 0 ]; then
    cat > /dev/null
fi

set -euo pipefail

BRAIN_DIR="${1:-${CLAUDE_PROJECT_DIR:-$(pwd)}/brain}"
while [ "$BRAIN_DIR" != "/" ] && [ "${BRAIN_DIR%/}" != "$BRAIN_DIR" ]; do
    BRAIN_DIR="${BRAIN_DIR%/}"
done
INDEX="${BRAIN_DIR}/index.md"

[ -d "$BRAIN_DIR" ] || exit 0
[ -f "$INDEX" ] || printf '# Brain\n' > "$INDEX"

# All .md files except root index.md — relative paths without .md extension
disk=$(find "$BRAIN_DIR" -name "*.md" ! -path "${BRAIN_DIR}/index.md" -type f \
    | sed "s|^${BRAIN_DIR}/||; s|\.md$||" \
    | sort)

# Wikilinks in current index
indexed=$(sed -n 's/.*\[\[\([^]]*\)\]\].*/\1/p' "$INDEX" | sort -u)

# Exit fast if nothing changed (no new/removed files)
[ "$disk" = "$indexed" ] && exit 0

emit_files() {
    while IFS= read -r f; do
        [ -z "$f" ] && continue
        echo "- [[$f]]"
    done
}

dirs=$(printf '%s\n' "$disk" | grep '/' | sed 's|/.*||' | sort -u || true)

{
    echo "# Brain"
    for section in $dirs; do
        files=$(printf '%s\n' "$disk" | grep -E "^${section}(/|$)" || true)
        [ -z "$files" ] && continue
        header="$(printf '%s' "$section" | awk '{print toupper(substr($0,1,1)) substr($0,2)}')"
        printf '\n## %s\n' "$header"
        printf '%s\n' "$files" | emit_files
    done

    standalone=$(printf '%s\n' "$disk" | grep -v '/' | while IFS= read -r f; do
        [ -z "$f" ] && continue
        if printf '%s\n' "$dirs" | grep -Fxq "$f"; then
            continue
        fi
        echo "$f"
    done || true)
    if [ -n "$standalone" ]; then
        printf '\n## Other\n'
        printf '%s\n' "$standalone" | emit_files
    fi
    echo ""
} > "$INDEX"
