#!/usr/bin/env bash
# PreToolUse (Write|Edit|MultiEdit|Bash): recusa conteúdo ou comando que pareça
# ter segredo (tokens do GitHub, chaves de nuvem, chave privada, Bearer literal).
# Os padrões aqui não casam com eles mesmos, então o gitleaks não acusa este arquivo.
set -euo pipefail

texto="$(jq -r '.tool_input | [.. | strings] | join("\n")')"
[ -n "$texto" ] || exit 0

padroes=(
  'gh[pousr]_[A-Za-z0-9]{36}'
  'github_pat_[A-Za-z0-9_]{22,}'
  'AKIA[0-9A-Z]{16}'
  '-----BEGIN [A-Z ]*PRIVATE KEY-----'
  'xox[abprs]-[A-Za-z0-9-]{10,}'
  '(^|[^A-Za-z0-9])sk-[A-Za-z0-9_-]{20,}'
  'hvs\.[A-Za-z0-9_-]{20,}'
  'Bearer [A-Za-z0-9._~+/-]{20,}'
)

for p in "${padroes[@]}"; do
  if grep -Eq -- "$p" <<<"$texto"; then
    echo "Bloqueado pelo hook bloquear-segredos: o conteúdo parece ter um segredo (padrão: $p)." >&2
    echo "Nunca escreva token, chave ou URL privada em arquivo, commit, issue ou PR. URL e token do atalho entram só pelas perguntas de importação (#question)." >&2
    exit 2
  fi
done

exit 0
