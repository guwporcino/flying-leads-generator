---
description: Prepara o workspace — clona os repos, detecta stack e comandos, gera context/*.md
---

# /setup

1. Rode `scripts/bootstrap.sh`. Se falhar por autenticação, oriente: criar `.env` a partir de `.env.example` com
   `AZURE_DEVOPS_PAT` (escopo Code Read & Write) **ou** autenticar via Git Credential Manager; depois pare.
2. Para cada repo em `repos/` (pode usar um subagente Explore por repo, em paralelo):
   - Detecte a stack: `package.json` (Ionic/Angular/React/Capacitor/Cordova, versões), `*.csproj`/`*.sln` (.NET),
     `pom.xml`/`build.gradle` (Java), `requirements.txt`/`pyproject.toml`, `go.mod`, Dockerfile, pipelines `azure-pipelines*.yml`.
   - Descubra a default branch (`git -C repos/<Repo> symbolic-ref refs/remotes/origin/HEAD`).
   - Descubra os comandos reais de install, lint, test e build (scripts do package.json, pipeline do Azure, README).
     Prefira os mesmos do pipeline de CI. Use comandos não interativos (ex.: `CI=true npm test -- --watchAll=false`).
   - Leia README, estrutura de pastas e 2–3 arquivos representativos para extrair convenções.
3. Atualize `harness.config.json` (`stack`, `defaultBranch`, `commands.*`) — preserve o resto do arquivo.
4. Reescreva `context/<Repo>.md` (todas as seções, sem "PENDENTE"), curto e factual, com caminhos reais.
   No IonicApp, mapeie também onde ficam rotas, services de API, interceptors, textos e analytics — é o que o
   `app-atual-analyst` mais consulta. Se o arquivo já tiver conteúdo escrito pelo time, preserve-o e só complemente.
5. Pergunte ao usuário se deve rodar `install` em cada repo agora; se sim, rode e depois
   `STEPS="lint test" scripts/validate.sh <Repo>` para confirmar que os comandos funcionam. Reporte o resultado real.
6. Mostre um resumo: stack de cada repo, comandos configurados, o que ficou sem configurar.
