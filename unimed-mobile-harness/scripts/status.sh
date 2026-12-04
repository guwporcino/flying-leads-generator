#!/usr/bin/env bash
# Painel resumido: branch, ahead/behind e arquivos modificados de cada repo.
source "$(dirname "$0")/lib.sh"
printf "%-10s %-40s %-14s %s\n" REPO BRANCH "AHEAD/BEHIND" "MODIFICADOS"
for name in $(repo_names); do
  path="$(repo_path "$name")"
  if [[ ! -d "$path/.git" ]]; then printf "%-10s %s\n" "$name" "(não clonado)"; continue; fi
  branch="$(git -C "$path" rev-parse --abbrev-ref HEAD)"
  ab="-"
  if git -C "$path" rev-parse --verify --quiet "origin/$branch" >/dev/null; then
    ab="$(git -C "$path" rev-list --left-right --count "HEAD...origin/$branch" | awk '{print "+"$1"/-"$2}')"
  fi
  dirty="$(git -C "$path" status --porcelain | wc -l | tr -d ' ')"
  printf "%-10s %-40s %-14s %s\n" "$name" "$branch" "$ab" "$dirty"
done
