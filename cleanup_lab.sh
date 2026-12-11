#!/usr/bin/env bash
set -euo pipefail

TARGET_DIR="${1:-}"
DRY_RUN="${2:-true}"

if [[ -z "$TARGET_DIR" ]]; then
  echo "Usage: $0 <target_directory> [dry_run: true|false]"
  exit 1
fi

# Resolve to an absolute path and block filesystem root or home-level shortcuts
RESOLVED_DIR="$(realpath -m "$TARGET_DIR")"
if [[ "$RESOLVED_DIR" == "/" || "$RESOLVED_DIR" == "$HOME" || -z "$RESOLVED_DIR" ]]; then
  echo "Refusing to operate on restricted path: $RESOLVED_DIR"
  exit 1
fi

if [[ ! -d "$RESOLVED_DIR" ]]; then
  echo "Target is not a directory: $RESOLVED_DIR"
  exit 1
fi

if [[ "$DRY_RUN" == "true" ]]; then
  echo "[DRY RUN] Files and subdirectories that would be removed inside $RESOLVED_DIR:"
  find "$RESOLVED_DIR" -mindepth 1 -print
else
  echo "Deleting contents inside $RESOLVED_DIR..."
  find "$RESOLVED_DIR" -mindepth 1 -exec rm -rf -- {} +
  echo "Cleanup complete."
fi
