---
description: Levanta ou define o contrato de API de um endpoint/feature e seus consumidores
argument-hint: "<endpoint, recurso ou feature>"
---
Assunto: **$ARGUMENTS** (se vazio, pergunte).

1. Dispare `api-contract-analyst` para mapear o(s) endpoint(s) existentes e os consumidores no IonicApp e no ReactApp.
2. Se for um contrato **novo ou alterado**, proponha a especificação (rota, verbo, auth, request, response, erros com
   status e mensagem, paginação, versionamento) seguindo o padrão dos endpoints existentes. Classifique cada mudança
   como aditiva / comportamental / quebra e ofereça alternativa retrocompatível para o AppAtual.
3. Grave em `work/<slug>/api-contract.md` quando houver uma tarefa em andamento (pergunte o slug se não estiver claro).
