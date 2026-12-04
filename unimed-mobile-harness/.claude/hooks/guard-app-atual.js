#!/usr/bin/env node
// PreToolUse hook: impede edição de arquivos do AppAtual (repos/IonicApp) a menos que ele esteja numa branch
// de correção ou feature (criada por scripts/branch.sh). Em equiparação o AppAtual fica na default branch,
// então qualquer Edit/Write nele é bloqueado. Também impede edição de .env.
const fs = require('fs');
const path = require('path');
const { execFileSync } = require('child_process');

const root = path.resolve(__dirname, '..', '..');
const config = JSON.parse(fs.readFileSync(path.join(root, 'harness.config.json'), 'utf8'));
const appAtualDir = path.join(root, config.reposDir, config.appAtual);
const allowed = [config.branchPrefixes.correcao, config.branchPrefixes.feature].map((p) => p + '/');

let input = '';
process.stdin.on('data', (c) => (input += c));
process.stdin.on('end', () => {
  let filePath;
  try {
    const data = JSON.parse(input || '{}');
    filePath = data.tool_input && (data.tool_input.file_path || data.tool_input.notebook_path);
  } catch {
    process.exit(0);
  }
  if (!filePath) process.exit(0);
  const abs = path.resolve(root, filePath);

  if (path.basename(abs) === '.env' && abs.startsWith(root)) {
    console.error('Bloqueado: .env contém credenciais e não deve ser editado pelo Claude. Peça ao usuário.');
    process.exit(2);
  }

  if (abs !== appAtualDir && !abs.startsWith(appAtualDir + path.sep)) process.exit(0);

  let branch = '';
  try {
    branch = execFileSync('git', ['-C', appAtualDir, 'rev-parse', '--abbrev-ref', 'HEAD'], { encoding: 'utf8' }).trim();
  } catch {}
  if (allowed.some((p) => branch.startsWith(p))) process.exit(0);

  console.error(
    `Bloqueado: ${config.appAtual} é o AppAtual e está na branch "${branch || '?'}". ` +
      `Ele é somente leitura em equiparações. Para correção/feature no AppAtual, crie a branch com ` +
      `scripts/branch.sh <correcao|feature> <slug> ${config.appAtual}.`
  );
  process.exit(2);
});
