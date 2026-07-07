#!/bin/bash
set -euo pipefail

# Validate all Agent SOPs in sops/ using validate-sop.sh
# Usage: bash scripts/validate-all.sh  (run from repository root)

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(dirname "$SCRIPT_DIR")"
FAILED=0
COUNT=0

shopt -s nullglob
for sop in "$REPO_ROOT"/sops/*.sop.md; do
    COUNT=$((COUNT + 1))
    if ! bash "$SCRIPT_DIR/validate-sop.sh" "$sop"; then
        FAILED=$((FAILED + 1))
    fi
    echo "----------------------------------------"
done
shopt -u nullglob

if [ "$COUNT" -eq 0 ]; then
    echo "❌ No .sop.md files found in sops/"
    exit 1
fi

echo "Validated $COUNT SOP(s), $FAILED failure(s)"
[ "$FAILED" -eq 0 ] && exit 0 || exit 1
