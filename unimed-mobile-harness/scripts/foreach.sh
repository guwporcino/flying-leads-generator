#!/usr/bin/env bash
# Executa um comando em cada repo clonado. Ex.: scripts/foreach.sh git log -1 --oneline
source "$(dirname "$0")/lib.sh"
[[ $# -ge 1 ]] || { err "Uso: $0 <comando...>"; exit 2; }
status=0
for name in $(repo_names); do
  path="$(repo_path "$name")"; [[ -d "$path" ]] || continue
  info "── $name"
  (cd "$path" && "$@") || status=1
done
exit $status
