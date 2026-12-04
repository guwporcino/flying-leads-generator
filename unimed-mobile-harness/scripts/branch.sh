#!/usr/bin/env bash
# Cria (ou reaproveita) a mesma branch de trabalho em um ou mais repos, a partir da default branch atualizada.
# Uso: scripts/branch.sh <tipo: equiparacao|correcao|feature> <slug> <Repo> [Repo...]
source "$(dirname "$0")/lib.sh"
[[ $# -ge 3 ]] || { err "Uso: $0 <equiparacao|correcao|feature> <slug> <Repo> [Repo...]"; exit 2; }
tipo="$1"; slug="$2"; shift 2
prefix="$(cfg "branchPrefixes.$tipo")"; [[ -n "$prefix" ]] || { err "Tipo inválido: $tipo"; exit 2; }
[[ "$slug" =~ ^[a-z0-9][a-z0-9._-]*$ ]] || { err "Slug inválido: use minúsculas, números, '-', '.', '_'"; exit 2; }
branch="$prefix/$slug"
for name in "$@"; do
  path="$(repo_path "$name")"
  [[ -d "$path/.git" ]] || { err "$name não clonado"; exit 1; }
  if [[ "$name" == "$(cfg appAtual)" && "$tipo" == "equiparacao" ]]; then
    warn "$name é o AppAtual (somente leitura em equiparação) — branch não criada"; continue
  fi
  if [[ -n "$(git -C "$path" status --porcelain)" ]]; then err "$name tem alterações locais; faça commit/stash antes"; exit 1; fi
  agit -C "$path" fetch --quiet origin
  if git -C "$path" rev-parse --verify --quiet "$branch" >/dev/null; then
    git -C "$path" checkout --quiet "$branch"; ok "$name: usando branch existente $branch"
  elif git -C "$path" rev-parse --verify --quiet "origin/$branch" >/dev/null; then
    git -C "$path" checkout --quiet -b "$branch" --track "origin/$branch"; ok "$name: branch remota $branch"
  else
    base="$(default_branch "$name")"
    git -C "$path" checkout --quiet -b "$branch" "origin/$base"; ok "$name: $branch criada a partir de origin/$base"
  fi
done
