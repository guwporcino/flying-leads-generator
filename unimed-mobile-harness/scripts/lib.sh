#!/usr/bin/env bash
# Funções compartilhadas pelos scripts do harness.
set -euo pipefail

HARNESS_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONFIG="$HARNESS_ROOT/harness.config.json"

# Carrega .env local (PAT etc.), se existir.
if [[ -f "$HARNESS_ROOT/.env" ]]; then
  set -a; # shellcheck disable=SC1091
  source "$HARNESS_ROOT/.env"; set +a
fi

# Lê um caminho do harness.config.json (ex.: cfg repos.IonicApp.url). Imprime vazio se null.
cfg() {
  node -e '
    const c = require(process.argv[1]);
    const v = process.argv[2].split(".").reduce((o, k) => (o == null ? o : o[k]), c);
    if (v == null) process.exit(0);
    process.stdout.write(typeof v === "object" ? JSON.stringify(v) : String(v));
  ' "$CONFIG" "$1"
}

repo_names() {
  node -e 'console.log(Object.keys(require(process.argv[1]).repos).join("\n"))' "$CONFIG"
}

repos_dir() { echo "$HARNESS_ROOT/$(cfg reposDir)"; }
repo_path() { echo "$(repos_dir)/$1"; }

# git com o PAT injetado só nesta chamada (nunca gravado no .git/config).
agit() {
  if [[ -n "${AZURE_DEVOPS_PAT:-}" ]]; then
    local b64
    b64=$(printf ':%s' "$AZURE_DEVOPS_PAT" | base64 | tr -d '\n')
    git -c http.extraHeader="Authorization: Basic $b64" "$@"
  else
    git "$@"
  fi
}

default_branch() {
  local name="$1" path; path="$(repo_path "$1")"
  local b; b="$(cfg "repos.$name.defaultBranch")"
  if [[ -z "$b" ]]; then
    b="$(git -C "$path" symbolic-ref --quiet --short refs/remotes/origin/HEAD 2>/dev/null | sed 's#^origin/##' || true)"
  fi
  echo "${b:-main}"
}

c_bold=$'\e[1m'; c_green=$'\e[32m'; c_yellow=$'\e[33m'; c_red=$'\e[31m'; c_reset=$'\e[0m'
info() { echo "${c_bold}$*${c_reset}"; }
ok()   { echo "${c_green}✔${c_reset} $*"; }
warn() { echo "${c_yellow}!${c_reset} $*"; }
err()  { echo "${c_red}✘${c_reset} $*" >&2; }
