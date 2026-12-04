---
description: Revisa as alterações da branch atual em cada repo alterado
argument-hint: "[slug]"
---
1. Identifique os repos com alterações em relação à default branch (`git -C repos/<Repo> diff origin/<default>...HEAD`
   mais alterações não commitadas). Se houver slug (`$ARGUMENTS` ou inferido da branch), leia `work/<slug>/`.
2. Para cada repo, revise o diff considerando `context/<Repo>.md`: bugs de lógica, tratamento de erro, segurança
   (tokens, dados pessoais e de saúde em logs — LGPD), testes faltando, aderência às convenções.
3. Entre repos: o contrato usado pelo app bate com o que a Api expõe? A mudança na Api é retrocompatível com o IonicApp?
4. Se a branch for `parity/*`, dispare `parity-reviewer`.
5. Rode `scripts/validate.sh` nos repos alterados e inclua o resultado.
6. Entregue os achados ordenados por severidade, com `arquivo:linha` e sugestão de correção. Não aplique correções sem pedir.
