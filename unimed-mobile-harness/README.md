# Harness multi-repo — Mobile (IonicApp · ReactApp · Api)

Workspace para o Claude Code trabalhar nos três repositórios do projeto **Mobile** (Azure DevOps
`unimedcampinas`) como um sistema só: mesmo contexto, mesmas branches, validação e PRs coordenados.

- **IonicApp**: o **AppAtual**, em produção. É a referência de comportamento.
- **ReactApp**: o app novo.
- **Api** (AppAPI): o backend dos dois.

📘 **Guia de uso para o time: [GUIA.md](GUIA.md)**

## Primeiro uso

```bash
git clone <url-deste-harness> mobile-harness && cd mobile-harness
cp .env.example .env   # opcional: AZURE_DEVOPS_PAT=... (ou use o Git Credential Manager)
claude
```

No Claude Code:

```
/setup
```

O `/setup` clona os repos em `repos/`, detecta a stack e os comandos de lint/test/build de cada um, grava em
`harness.config.json` e gera `context/<Repo>.md` com as convenções. Revise esses arquivos e faça commit: eles são
o conhecimento compartilhado do time.

## Comandos

| Comando | O que faz |
|---|---|
| `/dev [descrição ou AB#id]` | Fluxo completo. Pergunta se é **Equiparação**, **Correção** ou **Nova feature** e quais repos alterar, cria `work/<slug>/` e a mesma branch nos repos, analisa, planeja, pede aprovação, implementa, valida e oferece commit/PR |
| `/equiparacao-mapa <fluxo>` | Só a análise: como o fluxo funciona hoje no AppAtual e o que já existe no ReactApp |
| `/contrato-api <assunto>` | Contrato de endpoints, consumidores e análise de retrocompatibilidade |
| `/review [slug]` | Revisão multi-repo do diff da branch (com checagem de paridade em `parity/*`) |
| `/pr [slug]` | Push e PRs no Azure DevOps, com links cruzados entre os repos |
| `/sync`, `/status`, `/setup` | Manutenção do workspace |

### O que o `/dev` faz em cada tipo

**Equiparação**: antes de qualquer decisão, o subagente `app-atual-analyst` mapeia como o fluxo é feito hoje no
IonicApp (rotas, telas, regras, validações, chamadas de API, textos, estados de loading/vazio/erro, storage,
permissões, analytics, plugins nativos e casos de borda), sempre com `arquivo:linha`. O resultado vai para
`work/<slug>/parity-map.md`. Em seguida o `react-app-explorer` mapeia o que reaproveitar no ReactApp e o
`api-contract-analyst` confere os endpoints. Divergências em relação ao AppAtual só entram com aprovação. No fim,
o `parity-reviewer` confere a implementação item por item contra o mapa. O IonicApp é somente leitura, e um hook
bloqueia edições nele.

**Correção**: registra os passos de reprodução, acha a causa raiz com evidência e verifica se o mesmo bug existe no
outro app. Escreve um teste de regressão que falha antes da correção e aplica a correção mínima.

**Nova feature**: levanta requisitos (incluindo LGPD e dados de saúde), define primeiro o contrato de API (aditivo e
retrocompatível com o AppAtual), compara abordagens, planeja e implementa começando pela Api.

## Estrutura

```
CLAUDE.md                 regras do workspace (lidas pelo Claude em toda sessão)
harness.config.json       repos, papéis, stack, comandos, prefixos de branch
context/<Repo>.md         convenções de cada repo (geradas pelo /setup, editáveis)
templates/                spec de equiparação/correção/feature + mapa de paridade
work/<slug>/              artefatos de cada tarefa (spec, parity-map, contrato): memória entre sessões
scripts/                  bootstrap, sync, status, branch, validate, foreach
.claude/commands/         slash commands
.claude/agents/           subagentes (analistas e revisor de paridade)
.claude/hooks/            guarda do AppAtual
repos/                    clones (ignorado pelo git)
```

## Branches

`scripts/branch.sh <tipo> <slug> <Repos...>` cria a **mesma** branch em todos os repos da tarefa, a partir da default
branch atualizada: `parity/<slug>`, `bugfix/<slug>` ou `feature/<slug>` (configurável em `harness.config.json`).
Em equiparação, o IonicApp não recebe branch e continua somente leitura.

## Credenciais

O `AZURE_DEVOPS_PAT` do `.env` é injetado por chamada (`http.extraHeader`) e nunca é gravado no `.git/config` nem
nas URLs. O `.env` está no `.gitignore` e bloqueado para leitura e edição pelo Claude.
