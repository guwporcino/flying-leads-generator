# Harness multi-repo — Unimed Campinas / Mobile

Este diretório **não é** um dos apps: é o workspace que orquestra três repositórios do Azure DevOps
(`unimedcampinas/Mobile`), clonados em `repos/` (ignorado pelo git do harness).

| Repo | Caminho | Papel |
|------|---------|-------|
| **IonicApp** | `repos/IonicApp` | **AppAtual**: app em produção. Fonte da verdade de comportamento para equiparações. |
| **ReactApp** | `repos/ReactApp` | App novo. Destino das equiparações e das novas features. |
| **Api** (AppAPI) | `repos/Api` | Backend consumido pelos dois apps. |

Configuração central: `harness.config.json` (URLs, stack, comandos de lint/test/build e prefixos de branch).
Convenções de cada repo: `context/<Repo>.md` (geradas e mantidas pelo `/setup`). **Leia o arquivo de
contexto do repo antes de alterá-lo.**

## Comandos (slash commands)

| Comando | Para quê |
|---------|----------|
| `/setup` | Clona/atualiza os repos, detecta stack e comandos, gera `context/*.md` |
| `/sync` | Atualiza todos os repos (fetch + fast-forward seguro) |
| `/status` | Painel de branches e alterações nos 3 repos |
| `/dev` | Fluxo principal de desenvolvimento: pergunta se é **equiparação**, **correção** ou **nova feature** e conduz cada caso |
| `/equiparacao-mapa <tela/fluxo>` | Só mapeia como algo funciona hoje no AppAtual (sem implementar) |
| `/contrato-api <endpoint/feature>` | Levanta/define o contrato de API usado pelos apps |
| `/review` | Revisão das alterações da branch atual nos repos alterados |
| `/pr` | Abre PRs no Azure DevOps para os repos alterados, linkados entre si |

## Regras do workspace

1. **Operações git sempre no repo certo**: use `git -C repos/<Repo> ...` ou os scripts em `scripts/`.
   O git da raiz versiona só o harness.
2. **AppAtual é somente leitura em equiparações.** Não edite `repos/IonicApp` em uma tarefa de equiparação.
   Se encontrar bug no AppAtual durante a análise, registre em `work/<slug>/` e avise o usuário.
3. **Equiparação = replicar comportamento, não código.** O ReactApp segue as próprias convenções
   (`context/ReactApp.md`); o que deve ser igual é o resultado para o usuário: regras de negócio, validações,
   textos, estados (loading/vazio/erro), chamadas de API, permissões e analytics.
   Qualquer diferença intencional precisa estar registrada na seção "Divergências" do `parity-map.md` e
   aprovada pelo usuário.
4. **API retrocompatível.** O AppAtual continua em produção consumindo a Api. Mudanças de contrato devem ser
   aditivas (novo campo opcional, novo endpoint, versionamento). Quebra de contrato só com aprovação explícita.
5. **Mesmo nome de branch em todos os repos de uma tarefa** (`scripts/branch.sh`), para facilitar PRs ligados.
6. **Artefatos da tarefa** ficam em `work/<slug>/` (spec, mapa de equiparação, plano, notas de validação).
   É a memória da tarefa entre sessões: leia antes de retomar.
7. **Nunca** grave credenciais (PAT, tokens, senhas) em arquivos versionados ou na URL de remotes.
   O PAT vem de `.env` (`AZURE_DEVOPS_PAT`) e é injetado só por chamada (`scripts/lib.sh: agit`).
8. Antes de dizer que terminou: rode `scripts/validate.sh <Repo>` e mostre o resultado real.
   Se um comando não estiver configurado, diga isso — não declare sucesso.
9. Commit/push/PR só quando o usuário pedir (ou confirmar na etapa final do `/dev`).

## Scripts

```bash
scripts/bootstrap.sh                       # clona o que falta, atualiza o resto
scripts/sync.sh [Repo...]                  # fetch + ff-only
scripts/status.sh                          # painel
scripts/branch.sh <tipo> <slug> <Repo...>  # cria a mesma branch nos repos
scripts/validate.sh [Repo...]              # lint/test/build configurados (padrão: repos alterados)
scripts/foreach.sh <cmd...>                # roda um comando em cada repo
```
