#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
# shellcheck source=lib/pathguard.sh
source "$SCRIPT_DIR/lib/pathguard.sh"

usage() {
  cat <<'EOF'
Usage: pathguard.sh [options]

Audit a PATH string, remove duplicate entries, and report missing directories.

Options:
  --path VALUE      Colon-separated path string (default: current PATH)
  --format FORMAT   text or csv (default: text)
  --snippet         Print only a deduplicated export line
  --strict          Exit 1 when a directory is missing
  --help            Show this help
  --version         Show version
EOF
}

format=text
strict=0
snippet=0
target_path=${PATH:-}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --path)
      if [ "$#" -lt 2 ]; then
        printf 'missing value for --path\n' >&2
        exit 2
      fi
      target_path=$2
      shift 2
      ;;
    --format)
      if [ "$#" -lt 2 ]; then
        printf 'missing value for --format\n' >&2
        exit 2
      fi
      format=$2
      shift 2
      ;;
    --snippet)
      snippet=1
      shift
      ;;
    --strict)
      strict=1
      shift
      ;;
    --help|-h)
      usage
      exit 0
      ;;
    --version)
      printf 'pathguard 0.1.0\n'
      exit 0
      ;;
    *)
      printf 'unknown option: %s\n' "$1" >&2
      exit 2
      ;;
  esac
done

if [ "$format" != "text" ] && [ "$format" != "csv" ]; then
  printf 'unsupported format: %s\n' "$format" >&2
  exit 2
fi

if [ "$snippet" -eq 1 ]; then
  pathguard_snippet "$target_path"
  exit 0
fi

if [ "$format" = "csv" ]; then
  pathguard_csv "$target_path"
else
  cleaned=$(pathguard_dedupe "$target_path")
  pathguard_audit_text "$target_path" "$cleaned"
fi

if [ "$strict" -eq 1 ] && [ -n "$(pathguard_missing "$target_path")" ]; then
  exit 1
fi

exit 0
