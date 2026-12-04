#!/usr/bin/env bash
# Clona os repositórios que ainda não existem em repos/ e atualiza os que já existem.
source "$(dirname "$0")/lib.sh"
mkdir -p "$(repos_dir)"
status=0
for name in $(repo_names); do
  path="$(repo_path "$name")"; url="$(cfg "repos.$name.url")"
  if [[ -d "$path/.git" ]]; then
    ok "$name já clonado — atualizando"
    "$HARNESS_ROOT/scripts/sync.sh" "$name" || status=1
  else
    info "Clonando $name ..."
    if agit clone "$url" "$path"; then ok "$name clonado"; else err "Falha ao clonar $name (verifique credenciais / AZURE_DEVOPS_PAT)"; status=1; fi
  fi
done
exit $status
