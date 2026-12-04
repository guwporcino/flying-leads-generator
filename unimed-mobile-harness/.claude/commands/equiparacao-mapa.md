---
description: Mapeia como uma tela/fluxo funciona hoje no AppAtual (IonicApp), sem implementar
argument-hint: "<tela ou fluxo, ex.: 'login com biometria'>"
---
Objetivo: produzir apenas o mapa de equiparação de **$ARGUMENTS** (se vazio, pergunte qual tela/fluxo).

1. Defina um slug (kebab-case) e crie `work/<slug>/` se não existir.
2. `scripts/sync.sh IonicApp ReactApp`.
3. Dispare `app-atual-analyst` (grava `work/<slug>/parity-map.md`) e, em paralelo, `api-contract-analyst` para os
   endpoints do fluxo.
4. Em seguida dispare `react-app-explorer` com o mapa para preencher a seção 13 (equivalência no ReactApp).
5. Apresente o resumo (fluxo, regras, endpoints, o que já existe no ReactApp, divergências prováveis e dúvidas).
   Sugira `/dev` com esse slug para implementar.
