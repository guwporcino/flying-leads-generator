#!/usr/bin/env bash
# Faz fetch de todos (ou dos repos passados como argumento) e fast-forward da branch atual
# quando ela não tem alterações locais. Nunca faz merge/rebase automático.
source "$(dirname "$0")/lib.sh"
targets=("$@"); [[ ${#targets[@]} -eq 0 ]] && mapfile -t targets < <(repo_names)
status=0
for name in "${targets[@]}"; do
  path="$(repo_path "$name")"
  [[ -d "$path/.git" ]] || { warn "$name não clonado — rode scripts/bootstrap.sh"; status=1; continue; }
  agit -C "$path" fetch --prune --quiet origin || { err "$name: fetch falhou"; status=1; continue; }
  branch="$(git -C "$path" rev-parse --abbrev-ref HEAD)"
  if [[ -n "$(git -C "$path" status --porcelain)" ]]; then
    warn "$name ($branch): alterações locais — apenas fetch"
  elif git -C "$path" rev-parse --verify --quiet "origin/$branch" >/dev/null; then
    if git -C "$path" merge --ff-only --quiet "origin/$branch" 2>/dev/null; then ok "$name ($branch) atualizado"
    else warn "$name ($branch) divergiu de origin/$branch — resolva manualmente"; fi
  else
    ok "$name ($branch) sem upstream — apenas fetch"
  fi
done
exit $status
