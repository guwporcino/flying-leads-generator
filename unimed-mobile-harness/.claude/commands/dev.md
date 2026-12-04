---
description: Fluxo de desenvolvimento multi-repo — equiparação, correção ou nova feature
argument-hint: "[descrição curta ou ID do work item]"
---

# /dev — desenvolvimento multi-repo

Pedido inicial do usuário (pode estar vazio): **$ARGUMENTS**

Siga as etapas na ordem. Não pule etapas e não comece a codar antes da etapa 4 ser aprovada.

## Etapa 0 — Pré-condições
1. Rode `scripts/status.sh`. Se algum repo não estiver clonado, rode `scripts/bootstrap.sh`; se falhar por credencial,
   explique ao usuário como configurar (`.env` com `AZURE_DEVOPS_PAT` ou Git Credential Manager) e pare.
2. Se algum `context/*.md` ainda tiver "PENDENTE", avise e sugira `/setup` (pode continuar se o usuário quiser).
3. Se houver alterações locais não commitadas em algum repo, mostre e pergunte o que fazer antes de seguir.

## Etapa 1 — Classificar a tarefa
Use a ferramenta **AskUserQuestion** (não pergunte em texto livre) com estas perguntas, numa única chamada:

- **"Que tipo de tarefa é esta?"** (header: `Tipo`)
  - `Equiparação` — replicar no ReactApp algo que já existe no AppAtual (IonicApp)
  - `Correção` — corrigir um bug em um ou mais repos
  - `Nova feature` — funcionalidade que não existe no AppAtual
- **"Quais repositórios devem ser alterados?"** (header: `Repos`, multiSelect)
  - `ReactApp`, `Api`, `IonicApp` — para equiparação, o IonicApp é somente leitura; se o usuário marcar,
    explique a regra e desconsidere.

Se `$ARGUMENTS` estiver vazio ou vago, peça também (em texto, na mesma resposta após a classificação) a descrição
e o ID do work item do Azure Boards, se houver.

Defina um **slug** curto em kebab-case (ex.: `123-segunda-via-boleto`; use o ID do work item como prefixo quando houver).
Crie `work/<slug>/` e copie o template do tipo (`templates/equiparacao.md`, `templates/correcao.md` ou
`templates/feature.md`) para `work/<slug>/spec.md`, preenchendo cabeçalho e escopo.
Se `work/<slug>/` já existir, **é uma retomada**: leia tudo o que está lá e continue de onde parou.

Depois crie as branches: `scripts/branch.sh <equiparacao|correcao|feature> <slug> <Repos...>`.

---

## Etapa 2A — EQUIPARAÇÃO: entender como é feito hoje no AppAtual
O objetivo é que o ReactApp se comporte **igual** ao AppAtual. A análise do AppAtual vem antes de qualquer decisão.

1. Rode `scripts/sync.sh IonicApp` e registre branch + commit do IonicApp analisado.
2. Dispare em paralelo (Agent tool):
   - **`app-atual-analyst`** — prompt com o escopo da equiparação e o slug; ele grava `work/<slug>/parity-map.md`.
   - **`api-contract-analyst`** — endpoints usados pelo fluxo (se ainda não souber quais, peça para buscar a partir das
     telas/serviços do IonicApp relacionados ao escopo) e se o ReactApp já os consome.
3. Com o mapa pronto, dispare **`react-app-explorer`** passando o `parity-map.md` para levantar o que já existe no
   ReactApp, as convenções a seguir e preencher a seção 13 (equivalência).
4. Leia você mesmo os trechos críticos citados (regras de negócio, chamadas de API) para confirmar o mapa.
   Corrija o `parity-map.md` se algo estiver errado.
5. Apresente ao usuário um resumo: fluxo atual, regras-chave, endpoints, o que será reaproveitado/criado no ReactApp,
   **divergências inevitáveis ou sugeridas** (seção 14) e dúvidas (seção 15). Use AskUserQuestion para que o usuário
   aprove/recuse cada divergência relevante. Registre as decisões no `parity-map.md`.
6. Melhorias que você notar no comportamento atual **não entram** na equiparação: liste-as em
   `work/<slug>/spec.md` em "Fora de escopo / melhorias sugeridas".

## Etapa 2B — CORREÇÃO: reproduzir e achar a causa raiz
1. Registre sintoma, ambiente e passos de reprodução no `spec.md` (pergunte o que faltar).
2. Localize o código envolvido no(s) repo(s) afetado(s). Se envolver chamada de API, use `api-contract-analyst`.
3. Encontre a **causa raiz** com evidência (`arquivo:linha`, `git log -L`/`git blame` para entender quando e por que
   o código mudou). Não proponha correção antes disso.
4. Verifique se o **mesmo bug existe no outro app** (IonicApp ↔ ReactApp) e registre. Se o bug estiver no ReactApp e
   não no IonicApp, compare com a implementação do IonicApp — pode ser uma falha de equiparação.
5. Se a causa estiver na Api, avalie o efeito da correção sobre os dois apps.

## Etapa 2C — NOVA FEATURE: requisitos e contrato
1. Esclareça requisitos com o usuário (uma pergunta por vez, prefira múltipla escolha via AskUserQuestion):
   objetivo, perfis de usuário, regras, estados de erro, dados sensíveis (LGPD — dados de saúde), se vai também para o
   IonicApp.
2. Se houver backend, defina primeiro o **contrato de API** (use `api-contract-analyst` para ver padrões existentes e
   o `/contrato-api` como guia). Tudo aditivo e retrocompatível com o AppAtual.
3. Use `react-app-explorer` para encontrar uma feature parecida que sirva de modelo.
4. Proponha 2–3 abordagens com trade-offs e uma recomendação; registre a escolhida no `spec.md`.

---

## Etapa 3 — Plano
Escreva em `work/<slug>/spec.md` (seção Plano) uma lista de passos pequenos e verificáveis, por repo, na ordem de
dependência: **Api primeiro** (contrato + testes), depois apps. Para cada passo: arquivos a criar/alterar e como validar.
Inclua os testes que serão escritos (para correção: o teste de regressão que falha antes da correção).

## Etapa 4 — Aprovação
Mostre o plano resumido e pergunte (AskUserQuestion): `Aprovar e implementar` / `Ajustar plano` / `Parar aqui`.

## Etapa 5 — Implementação
- Leia `context/<Repo>.md` antes de editar cada repo e siga as convenções do próprio repo.
- Escreva o teste antes do código quando o repo tiver testes (correção: teste que reproduz o bug primeiro).
- Equiparação: implemente seguindo o `parity-map.md` item a item; textos exatamente iguais, salvo divergência aprovada.
- Marque os passos concluídos no `spec.md` conforme avança (é o que permite retomar em outra sessão).
- Não altere `repos/IonicApp` em equiparação.

## Etapa 6 — Validação
1. `scripts/validate.sh <Repos alterados>` — mostre a saída real; corrija falhas. Comandos não configurados: informe.
2. Equiparação: dispare **`parity-reviewer`** com o slug e trate os achados.
3. Correção: confirme que o teste de regressão falhava antes e passa agora.
4. Registre os resultados em `work/<slug>/spec.md` (seção Validação).

## Etapa 7 — Fechamento
Resuma por repo: branch, arquivos alterados, testes, pendências e divergências aprovadas. Pergunte (AskUserQuestion)
se deve **commitar** (mensagem no padrão do repo, referenciando `AB#<id>` quando houver) e depois se deve rodar `/pr`.
