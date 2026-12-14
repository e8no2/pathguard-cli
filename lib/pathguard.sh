#!/usr/bin/env bash

pathguard_split_path() {
  local raw=$1
  local entry
  local -a entries=()

  IFS=: read -r -a entries <<< "$raw"
  for entry in "${entries[@]}"; do
    if [ -n "$entry" ]; then
      printf '%s\n' "$entry"
    fi
  done
}

pathguard_join_path() {
  local first=1
  local entry

  for entry in "$@"; do
    if [ "$first" -eq 1 ]; then
      printf '%s' "$entry"
      first=0
    else
      printf ':%s' "$entry"
    fi
  done
  printf '\n'
}

pathguard_dedupe() {
  local raw=$1
  local entry
  local -A seen=()
  local -a kept=()

  while IFS= read -r entry; do
    [ -z "$entry" ] && continue
    if [ -z "${seen[$entry]+x}" ]; then
      seen[$entry]=1
      kept+=("$entry")
    fi
  done < <(pathguard_split_path "$raw")

  pathguard_join_path "${kept[@]}"
}

pathguard_missing() {
  local raw=$1
  local entry

  while IFS= read -r entry; do
    [ -z "$entry" ] && continue
    if [ ! -d "$entry" ]; then
      printf '%s\n' "$entry"
    fi
  done < <(pathguard_split_path "$raw")
}

pathguard_csv_escape() {
  local value=$1
  local quote='"'
  value=${value//$quote/$quote$quote}
  printf '"%s"' "$value"
}

pathguard_csv() {
  local raw=$1
  local entry
  local status
  local -A seen=()

  printf 'status,entry\n'
  while IFS= read -r entry; do
    [ -z "$entry" ] && continue
    if [ ! -d "$entry" ]; then
      status=missing
    elif [ -n "${seen[$entry]+x}" ]; then
      status=duplicate
    else
      status=ok
    fi
    seen[$entry]=1
    printf '%s,%s\n' "$status" "$(pathguard_csv_escape "$entry")"
  done < <(pathguard_split_path "$raw")
}

pathguard_snippet() {
  local raw=$1
  printf 'export PATH="%s"\n' "$(pathguard_dedupe "$raw")"
}

pathguard_audit_text() {
  local raw=$1
  local cleaned=$2
  local entry
  local raw_count
  local unique_count
  local missing_count

  raw_count=$(pathguard_split_path "$raw" | wc -l | tr -d ' ')
  unique_count=$(pathguard_split_path "$cleaned" | wc -l | tr -d ' ')
  missing_count=$(pathguard_missing "$raw" | wc -l | tr -d ' ')

  printf 'PATH entries: %s\n' "$raw_count"
  printf 'Unique entries: %s\n' "$unique_count"
  printf 'Missing entries: %s\n' "$missing_count"

  if [ "$missing_count" -gt 0 ]; then
    printf 'Missing:\n'
    pathguard_missing "$raw" | while IFS= read -r entry; do
      printf '  %s\n' "$entry"
    done
  fi

  printf 'Export:\n'
  pathguard_snippet "$raw"
}
