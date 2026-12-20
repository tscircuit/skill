#!/usr/bin/env bash
set -euo pipefail

OUT="${1:-ai.txt}"
URL="${AI_TXT_URL:-https://docs.tscircuit.com/ai.txt}"
OUT_DIR="$(dirname "$OUT")"
mkdir -p "$OUT_DIR"
TMP_OUT="$(mktemp "${OUT_DIR}/.ai.txt.XXXXXX")"
trap 'rm -f "$TMP_OUT"' EXIT

if command -v curl >/dev/null 2>&1; then
  curl -fsSL "$URL" -o "$TMP_OUT"
elif command -v wget >/dev/null 2>&1; then
  wget -q -O "$TMP_OUT" "$URL"
else
  echo "Neither curl nor wget found. Install one of them to download ai.txt" >&2
  exit 127
fi

mv "$TMP_OUT" "$OUT"
trap - EXIT

echo "Wrote $OUT" >&2
