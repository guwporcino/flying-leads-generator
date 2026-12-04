---
description: Abre Pull Requests no Azure DevOps para os repos alterados, ligados entre si
argument-hint: "[slug]"
---
1. Identifique os repos com commits na branch da tarefa à frente da default branch. Se houver alterações não
   commitadas, mostre e pergunte se deve commitar antes. Leia `work/<slug>/spec.md` para montar a descrição.
2. Confirme com o usuário (AskUserQuestion) a lista de repos, a branch de destino e se os PRs serão draft.
3. Push: `git -C repos/<Repo> push -u origin <branch>` (com PAT, use a função `agit` de `scripts/lib.sh`:
   `bash -c 'source scripts/lib.sh && agit -C repos/<Repo> push -u origin <branch>'`).
4. Criação do PR — use o que estiver disponível, nesta ordem:
   - **Azure CLI**: `az repos pr create --organization https://dev.azure.com/unimedcampinas --project Mobile
     --repository <Repo> --source-branch <branch> --target-branch <default> --title "<título>"
     --description "<descrição>" [--draft] [--work-items <id>]`
   - **REST** com o PAT: `POST https://dev.azure.com/unimedcampinas/Mobile/_apis/git/repositories/<Repo>/pullrequests?api-version=7.1`.
   - Sem nenhum dos dois: gere o link
     `https://dev.azure.com/unimedcampinas/Mobile/_git/<Repo>/pullrequestcreate?sourceRef=<branch>&targetRef=<default>`
     e a descrição pronta para colar.
5. Descrição do PR: tipo (equiparação/correção/feature), resumo, work item (`AB#<id>`), validação executada,
   divergências aprovadas (equiparação) e **links para os PRs dos outros repos da mesma tarefa**
   (após criar todos, atualize as descrições com os links cruzados). Ordem sugerida de merge: Api antes dos apps.
6. Mostre os links dos PRs criados.
