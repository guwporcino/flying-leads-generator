#!/usr/bin/env bash
# Roda lint/test/build configurados no harness.config.json para os repos informados (padrão: todos com alterações).
# Uso: scripts/validate.sh [Repo...]   |   STEPS="lint test" scripts/validate.sh ReactApp
source "$(dirname "$0")/lib.sh"
steps=(${STEPS:-lint test build})
targets=("$@")
if [[ ${#targets[@]} -eq 0 ]]; then
  for name in $(repo_names); do
    path="$(repo_path "$name")"; [[ -d "$path/.git" ]] || continue
    base="$(default_branch "$name")"
    if [[ -n "$(git -C "$path" status --porcelain)" ]] || \
       [[ -n "$(git -C "$path" log --oneline "origin/$base..HEAD" 2>/dev/null)" ]]; then targets+=("$name"); fi
  done
fi
[[ ${#targets[@]} -gt 0 ]] || { ok "Nenhum repo com alterações"; exit 0; }
status=0
for name in "${targets[@]}"; do
  path="$(repo_path "$name")"
  for step in "${steps[@]}"; do
    cmd="$(cfg "repos.$name.commands.$step")"
    if [[ -z "$cmd" ]]; then warn "$name: '$step' não configurado (rode /setup)"; continue; fi
    info "── $name: $step → $cmd"
    if (cd "$path" && bash -c "$cmd"); then ok "$name: $step"; else err "$name: $step falhou"; status=1; fi
  done
done
exit $status
