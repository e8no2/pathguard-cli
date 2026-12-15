#!/usr/bin/env bash
set -euo pipefail

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
# shellcheck source=../lib/pathguard.sh
source "$ROOT/lib/pathguard.sh"

pass=0
fail=0
tmpdir=$(mktemp -d)
trap 'rm -rf "$tmpdir"' EXIT

check_eq() {
  local name=$1
  local expected=$2
  local actual=$3
  if [ "$expected" = "$actual" ]; then
    pass=$((pass + 1))
  else
    fail=$((fail + 1))
    printf 'FAIL %s\nexpected: %s\nactual:   %s\n' "$name" "$expected" "$actual" >&2
  fi
}

mkdir -p "$tmpdir/one" "$tmpdir/two"

check_eq "dedupe order" "$tmpdir/one:$tmpdir/two" "$(pathguard_dedupe "$tmpdir/one:$tmpdir/two:$tmpdir/one")"
check_eq "missing entry" "$tmpdir/gone" "$(pathguard_missing "$tmpdir/one:$tmpdir/gone")"

expected_csv=$(printf 'status,entry\nok,"%s"\nduplicate,"%s"\nmissing,"%s"' "$tmpdir/one" "$tmpdir/one" "$tmpdir/gone")
actual_csv=$(pathguard_csv "$tmpdir/one:$tmpdir/one:$tmpdir/gone")
check_eq "csv report" "$expected_csv" "$actual_csv"

expected_snippet=$(printf 'export PATH="%s:%s"' "$tmpdir/one" "$tmpdir/two")
check_eq "snippet output" "$expected_snippet" "$(pathguard_snippet "$tmpdir/one:$tmpdir/two:$tmpdir/one")"

set +e
"$ROOT/pathguard.sh" --strict --path "$tmpdir/one:$tmpdir/gone" >/dev/null
strict_status=$?
set -e
check_eq "strict exit" "1" "$strict_status"

printf 'pass=%s fail=%s\n' "$pass" "$fail"
if [ "$fail" -ne 0 ]; then
  exit 1
fi
