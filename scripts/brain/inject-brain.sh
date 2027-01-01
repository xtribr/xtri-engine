#!/usr/bin/env bash
# inject-brain.sh — Prints brain index at session start.
# Portable across GNU/Linux (VPS) and BSD/macOS (Mac mini M6).
# Usage: inject-brain.sh [brain_dir]

BRAIN_DIR="${1:-${CLAUDE_PROJECT_DIR:-$(pwd)}/brain}"
BRAIN_INDEX="${BRAIN_DIR}/index.md"

if [ -f "$BRAIN_INDEX" ]; then
  echo "Brain vault index — read the relevant files before acting:"
  echo ""
  cat "$BRAIN_INDEX"
fi
