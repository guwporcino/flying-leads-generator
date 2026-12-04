# Guia de uso: Harness Mobile com Claude Code

Este guia mostra como o time usa o harness para trabalhar no **IonicApp** (AppAtual), no **ReactApp** e na
**Api** com o Claude Code. Para detalhes técnicos da estrutura, veja o `README.md`.

---

## 1. Antes de começar

### Pré-requisitos
| Item | Para quê |
|---|---|
| **Claude Code** (CLI, VS Code ou app desktop) | Rodar os comandos `/dev`, `/setup` etc. |
| **Git** | Clonar e versionar os repositórios |
| **Node.js** (LTS) | Os scripts do harness leem a configuração com Node |
| **Acesso ao projeto Mobile** no Azure DevOps | Clonar IonicApp, ReactApp e Api |
| **Azure CLI** com a extensão `azure-devops` *(opcional)* | Permite que o `/pr` crie os PRs sozinho |
| Ferramentas de cada repo (SDKs, .NET, Android/iOS etc.) | Rodar lint, testes e build localmente |

### Autenticação no Azure DevOps
Escolha **uma** das opções:

- **Git Credential Manager** (recomendado): se você já consegue clonar os repos pelo terminal, não precisa fazer
  mais nada.
- **PAT (Personal Access Token)**:
  1. No Azure DevOps: *User settings → Personal access tokens → New token*.
  2. Escopos: **Code (Read & Write)**. Para o `/pr` criar PRs pela API, inclua também **Pull Request Threads**.
  3. Na pasta do harness: `cp .env.example .env` e preencha `AZURE_DEVOPS_PAT=...`.

> ⚠️ O `.env` nunca vai para o git e o Claude não tem permissão para lê-lo. Não cole o PAT no chat.

---

## 2. Primeira configuração (uma vez por máquina)

```bash
unzip unimed-mobile-harness.zip      # ou git clone do repositório do harness
cd mobile-harness
claude
```

Dentro do Claude Code:

```
/setup
```

O `/setup`:
1. clona os três repositórios em `repos/`;
2. detecta a stack e os comandos de **install, lint, test e build** de cada um;
3. grava esses comandos em `harness.config.json`;
4. escreve as convenções de cada repo em `context/IonicApp.md`, `context/ReactApp.md` e `context/Api.md`;
5. pergunta se deve instalar as dependências e testar os comandos.

**Revise o que ele gerou.** Os arquivos `context/*.md` são o que o Claude lê antes de mexer em cada repo. Se algo
estiver errado ou faltando (padrão de nomes, onde ficam os textos, como testar), corrija à mão. Se o harness estiver
num repositório compartilhado, faça commit para que todo o time se beneficie.

---

## 3. O dia a dia: `/dev`

Todo desenvolvimento começa com `/dev`. Você pode passar uma descrição curta ou o ID do work item:

```
/dev AB#4521 tela de segunda via de boleto
/dev corrigir crash ao abrir carteirinha sem internet
/dev
```

O Claude vai perguntar, com opções clicáveis:

1. **Que tipo de tarefa é esta?** → `Equiparação`, `Correção` ou `Nova feature`
2. **Quais repositórios devem ser alterados?** → `ReactApp`, `Api`, `IonicApp`

Depois ele:
- cria a pasta `work/<slug>/` com a especificação da tarefa (ex.: `work/4521-segunda-via-boleto/spec.md`);
- cria **a mesma branch** em todos os repos escolhidos (`parity/…`, `bugfix/…` ou `feature/…`);
- segue o fluxo do tipo escolhido (abaixo);
- **pede sua aprovação do plano antes de escrever código**;
- implementa, valida e pergunta se deve fazer commit e abrir os PRs.

### 3.1 Equiparação
Use quando a tela ou fluxo **já existe no IonicApp** e precisa existir igual no ReactApp.

O que acontece:
1. **Análise do AppAtual.** Um agente lê o IonicApp e documenta como o fluxo funciona hoje em
   `work/<slug>/parity-map.md`: rotas, telas, regras de negócio, validações, chamadas de API, textos exatos,
   loading/vazio/erro/offline, armazenamento local, permissões, analytics, plugins nativos e casos de borda.
   Cada item aponta o arquivo e a linha.
2. **Análise do ReactApp e da Api.** Outros agentes verificam o que já existe no ReactApp para reaproveitar, quais
   convenções seguir e se os endpoints usados estão disponíveis.
3. **Divergências.** Se algo não puder (ou não deva) ser igual, o Claude pergunta. Só entra o que você aprovar, e a
   decisão fica registrada no mapa.
4. **Implementação** no ReactApp (e na Api, se necessário), seguindo o mapa item por item.
5. **Revisão de paridade.** Um agente revisor confere a implementação contra o mapa e aponta o que está
   equivalente, divergente ou ausente.

Regras importantes:
- O IonicApp **não é alterado** numa equiparação. Um hook bloqueia qualquer edição nele.
- Equiparar é replicar **comportamento**, não código: o ReactApp segue os próprios padrões.
- Melhorias que aparecerem durante a análise vão para "Fora de escopo" no `spec.md`, não entram na tarefa.

> 💡 Quer só entender como algo funciona hoje, sem implementar? Use `/equiparacao-mapa <fluxo>`.

### 3.2 Correção
Use para bugs em qualquer um dos repos.

1. O Claude registra **sintoma, ambiente e passos para reproduzir**. Tenha em mãos: versão do app, plataforma
   (Android/iOS), usuário de teste, print ou log, se houver.
2. Encontra a **causa raiz** com evidência no código, antes de propor qualquer correção.
3. Verifica se o **mesmo bug existe no outro app** (IonicApp ↔ ReactApp). Se o bug só existe no ReactApp, compara
   com o IonicApp: pode ser uma falha de equiparação.
4. Escreve um **teste de regressão** que falha antes da correção e passa depois (quando o repo tem testes).
5. Aplica a **correção mínima**.

Para corrigir algo **no IonicApp**, marque `IonicApp` na pergunta de repositórios. A branch `bugfix/…` é criada
nele e o hook libera a edição.

### 3.3 Nova feature
Use quando a funcionalidade **não existe no AppAtual**.

1. O Claude esclarece os requisitos com perguntas (perfis de usuário, regras, erros, dados sensíveis e LGPD, se vai
   também para o IonicApp).
2. Se envolver backend, define **primeiro o contrato da API**, sempre aditivo, para não quebrar o IonicApp que está
   em produção.
3. Propõe 2 ou 3 abordagens com prós e contras e recomenda uma.
4. Planeja e implementa, **começando pela Api**.

---

## 4. Referência dos comandos

| Comando | Quando usar |
|---|---|
| `/setup` | Primeira vez, ou quando um repo mudar muito (nova stack, novos scripts) |
| `/dev [descrição]` | Começar **ou retomar** qualquer tarefa |
| `/status` | Ver em que branch cada repo está, alterações pendentes e tarefas em andamento |
| `/sync [Repo]` | Atualizar os repos com o remoto (nunca faz merge ou rebase sozinho) |
| `/equiparacao-mapa <fluxo>` | Só documentar como algo funciona hoje no IonicApp |
| `/contrato-api <assunto>` | Entender um endpoint, quem o consome e se uma mudança quebra o AppAtual |
| `/review [slug]` | Revisão do que foi feito em todos os repos da tarefa, antes do PR |
| `/pr [slug]` | Push e abertura dos PRs no Azure DevOps, com links entre os PRs de cada repo |

### Scripts (também podem ser usados direto no terminal)
```bash
scripts/status.sh                              # painel dos 3 repos
scripts/sync.sh                                # atualiza todos
scripts/branch.sh feature 4521-boleto ReactApp Api
scripts/validate.sh ReactApp                   # lint + test + build
STEPS="lint test" scripts/validate.sh Api      # só alguns passos
scripts/foreach.sh git log -1 --oneline        # comando em cada repo
```

---

## 5. Retomando uma tarefa

Tudo que importa fica em `work/<slug>/`:

| Arquivo | Conteúdo |
|---|---|
| `spec.md` | Escopo, plano com checkboxes, decisões, validação |
| `parity-map.md` | Mapa do AppAtual (equiparação) |
| `api-contract.md` | Contrato de API (quando houver) |

Para continuar no dia seguinte ou em outra sessão: rode `/dev` com o mesmo slug ou descrição. O Claude detecta a
pasta existente, lê o que foi feito e continua de onde parou.

> 💡 Se o harness estiver num repositório compartilhado, fazer commit de `work/<slug>/` permite que outra pessoa
> retome a tarefa ou revise a análise.

---

## 6. Boas práticas

- **Uma tarefa por vez por workspace.** As branches são compartilhadas entre os repos; misturar tarefas confunde
  o fluxo. Para trabalhar em duas tarefas em paralelo, use duas cópias do harness.
- **Leia o plano antes de aprovar.** É o momento mais barato para corrigir o rumo.
- **Na equiparação, revise o `parity-map.md`.** Você conhece o app; se o mapa estiver errado, a implementação também
  estará.
- **Responda as dúvidas em aberto** (seção 15 do mapa) em vez de deixar o Claude supor.
- **Mantenha o `context/*.md` atualizado.** Toda vez que o Claude errar uma convenção, corrija o arquivo de contexto.
- **Não peça para pular a validação.** Se lint, teste ou build falham, o Claude precisa mostrar a saída real.
- **Dados sensíveis:** não cole no chat dados reais de beneficiários (CPF, carteirinha, informações de saúde). Use
  massa de teste.

---

## 7. Problemas comuns

| Sintoma | Solução |
|---|---|
| `could not read Username for 'https://dev.azure.com'` | Configure o PAT no `.env` ou faça login pelo Git Credential Manager (seção 1) |
| `'test' não configurado (rode /setup)` | O comando daquele repo não foi detectado. Rode `/setup` ou preencha `commands` em `harness.config.json` |
| `Bloqueado: IonicApp é o AppAtual...` | Você está numa equiparação, e o IonicApp é somente leitura. Se a tarefa for correção/feature nele, crie a branch: `scripts/branch.sh correcao <slug> IonicApp` |
| `tem alterações locais; faça commit/stash antes` | Algum repo tem alterações pendentes. Rode `/status` e decida o que fazer com elas |
| `divergiu de origin/<branch>` | Sua branch local e a remota têm commits diferentes. Resolva manualmente (o harness nunca faz merge ou rebase sozinho) |
| `/pr` só mostrou um link | O Azure CLI não está instalado/logado e não há PAT com permissão de PR. Abra o link e cole a descrição gerada |
| `node: command not found` | Instale o Node.js LTS |

---

## 8. Personalizando

- **Prefixos de branch:** `branchPrefixes` em `harness.config.json`.
- **Comandos de validação:** `repos.<Repo>.commands` em `harness.config.json`.
- **Qual repo é o AppAtual:** campo `appAtual` em `harness.config.json`.
- **Fluxo do `/dev` e outros comandos:** `.claude/commands/*.md` (texto em português, fácil de ajustar).
- **Agentes de análise:** `.claude/agents/*.md`.
- **Templates de spec e de mapa de paridade:** `templates/`.

Sugestões de melhoria no harness: abra um PR no repositório do harness ou fale com quem o mantém.
