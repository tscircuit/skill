#!/usr/bin/env bash
set -euo pipefail

if ! command -v tsci >/dev/null 2>&1; then
  echo "tsci not found. Install it first:" >&2
  echo "  npm install -g tscircuit" >&2
  echo "  # or" >&2
  echo "  bun install --global tscircuit" >&2
  exit 127
fi

TARGET="${1:-.}"

# Determine starting directory (resolve to absolute path so parent walk works on relative paths)
if [[ -f "$TARGET" ]]; then
  TARGET_DIR="$(dirname "$TARGET")"
elif [[ -d "$TARGET" ]]; then
  TARGET_DIR="$TARGET"
else
  echo "Error: Target path does not exist: ${TARGET}" >&2
  exit 1
fi

# Walk up to find a tscircuit project (has tscircuit.config.json or tscircuit in package.json)
PROJECT_ROOT="$(cd "$TARGET_DIR" && pwd)"
FOUND_PROJECT=false
while true; do
  if [[ -f "$PROJECT_ROOT/tscircuit.config.json" ]]; then
    FOUND_PROJECT=true
    break
  fi
  if [[ -f "$PROJECT_ROOT/package.json" ]]; then
    if grep -q '"tscircuit"' "$PROJECT_ROOT/package.json" 2>/dev/null; then
      FOUND_PROJECT=true
      break
    fi
  fi
  PARENT_DIR="$(dirname "$PROJECT_ROOT")"
  if [[ "$PARENT_DIR" == "$PROJECT_ROOT" ]]; then
    break
  fi
  PROJECT_ROOT="$PARENT_DIR"
done

if [[ "$FOUND_PROJECT" != "true" ]]; then
  echo "Error: Not inside a tscircuit project." >&2
  echo "No tscircuit.config.json or tscircuit dependency found." >&2
  echo "Create a project with: tsci init" >&2
  exit 1
fi

echo "Running: tsci build ${TARGET}" >&2
tsci build "$TARGET"

echo "OK: tsci build" >&2
