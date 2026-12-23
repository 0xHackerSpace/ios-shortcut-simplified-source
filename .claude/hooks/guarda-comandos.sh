#!/usr/bin/env bash
# PreToolUse (Bash): bloqueia comandos destrutivos, leitura de .env e assinatura
# que envia o atalho a terceiros. Complementa o "deny" do settings.json, que só
# casa por prefixo. Bloqueio = exit 2 com o motivo no stderr (vai para o Claude).
set -euo pipefail

cmd="$(jq -r '.tool_input.command // empty')"
[ -n "$cmd" ] || exit 0

# Tira o corpo de heredocs e textos entre aspas com espaço (mensagens de commit,
# --body de issue/PR), para não bloquear quem só escreve SOBRE estas regras.
# shortcut: um comando perigoso escondido dentro de aspas com espaço passa; o deny do
# settings.json e o pedido de permissão cobrem o resto. Trocar por um parser de shell se der problema.
cmd="$(CMD="$cmd" python3 -c '
import os, re
c = os.environ["CMD"]
c = re.sub(r"<<-?\s*([\x27\x22]?)(\w+)\1([^\n]*)\n.*?(\n\s*\2\s*(\n|$)|$)", r"\3\n", c, flags=re.S)
c = re.sub(r"\x22[^\x22]*\s[^\x22]*\x22", "\x22\x22", c)
c = re.sub(r"\x27[^\x27]*\s[^\x27]*\x27", "\x27\x27", c)
print(c)
')"

bloquear() {
  echo "Bloqueado pelo hook guarda-comandos: $1" >&2
  echo "Se for mesmo necessário, peça ao mantenedor (humano) para fazer à mão." >&2
  exit 2
}

# Início de comando: começo da linha ou depois de ; & | ( ou espaço.
i='(^|[;&|(][[:space:]]*|[[:space:]])'

# git push forçado (--force, --force-with-lease, -f, refspec com +) ou direto na main.
if printf '%s' "$cmd" | grep -Eq "${i}git[[:space:]]+push([[:space:]]|$)"; then
  push="$(printf '%s' "$cmd" | grep -Eo "git[[:space:]]+push[^;&|]*" | head -1)"
  printf '%s' "$push" | grep -Eq '[[:space:]](--force|--force-with-lease|-[a-zA-Z]*f[a-zA-Z]*)([[:space:]=]|$)|[[:space:]]\+[^[:space:]]' \
    && bloquear "git push forçado é proibido. Faça um commit novo em vez de reescrever o histórico."
  # Destino main: explícito, ou implícito (sem refspec / HEAD) estando na main.
  args="$(printf '%s' "$push" | sed -E 's/^git[[:space:]]+push//' | tr -s '[:space:]' '\n' | grep -v '^-' | grep -v '^$' || true)"
  refspecs="$(printf '%s\n' "$args" | tail -n +2)"
  atual="$(git branch --show-current 2>/dev/null || true)"
  para_main=0
  printf '%s\n' "$refspecs" | grep -Eq '(^|:)(refs/heads/)?main$' && para_main=1
  if [ "$atual" = main ] && { [ -z "$refspecs" ] || printf '%s\n' "$refspecs" | grep -Eq '^HEAD$'; }; then para_main=1; fi
  if [ "$para_main" = 1 ]; then
    # Exceção: o primeiro push, quando a main ainda não existe no remoto.
    remoto="$(printf '%s\n' "$args" | head -1)"
    if [ -n "$(timeout 8 git ls-remote --heads "${remoto:-origin}" main 2>/dev/null || echo erro)" ]; then
      bloquear "push direto na main é proibido. Abra um PR a partir de uma branch."
    fi
  fi
fi

# GitHub: apagar repo/release, DELETE na API, merge com --admin (pula a proteção).
printf '%s' "$cmd" | grep -Eq "${i}gh[[:space:]]+repo[[:space:]]+(delete|archive|rename|edit)" \
  && bloquear "alterar ou apagar o repositório no GitHub é ação do mantenedor."
printf '%s' "$cmd" | grep -Eq "${i}gh[[:space:]]+release[[:space:]]+delete" \
  && bloquear "apagar release é ação do mantenedor."
printf '%s' "$cmd" | grep -Eq "${i}gh[[:space:]]+api.*(-X|--method)[[:space:]=]*DELETE" \
  && bloquear "DELETE na API do GitHub é ação do mantenedor."
printf '%s' "$cmd" | grep -Eq "${i}gh[[:space:]]+pr[[:space:]]+merge.*--admin" \
  && bloquear "merge com --admin pula a proteção de branch."

# Histórico e arquivos: reset --hard, pular hooks do git, rm recursivo.
printf '%s' "$cmd" | grep -Eq "${i}git[[:space:]]+reset[[:space:]].*--hard" \
  && bloquear "git reset --hard descarta trabalho."
printf '%s' "$cmd" | grep -Eq "${i}git[[:space:]]+[a-z-]+[[:space:]].*--no-verify" \
  && bloquear "--no-verify pula as verificações do git."
printf '%s' "$cmd" | grep -Eq "${i}rm[[:space:]]+(-[a-zA-Z]*[rR][a-zA-Z]*|--recursive)([[:space:]]|$)" \
  && bloquear "rm recursivo. Para limpar o build use 'make clean'."

# Leitura de .env por ferramentas comuns (o deny de Read não cobre o Bash).
leitores='cat|less|more|head|tail|bat|nl|grep|rg|sed|awk|xxd|od|strings|base64|cp|scp|source|\.'
printf '%s' "$cmd" | grep -Eq "${i}(${leitores})[[:space:]]([^;&|]*[[:space:]])?[\"']?([^[:space:]\"';&|]*/)?\.env(\.[A-Za-z0-9_-]+)?([\"'[:space:];&|]|$)" \
  && bloquear "leitura de .env. Segredos nunca entram no contexto do agente."

# cherri: compilar sempre com --skip-sign; nunca assinar por serviço remoto.
if printf '%s' "$cmd" | grep -Eq "${i}(\./)?cherri[[:space:]]"; then
  printf '%s' "$cmd" | grep -Eq -- '--routinehub-api-key|--signing-server' \
    && bloquear "assinatura remota envia o atalho a terceiros (decisão pendente, ver docs/seguranca-entrega.md §2.2)."
  if printf '%s' "$cmd" | grep -Eq '\.cherri([[:space:]]|$)' && ! printf '%s' "$cmd" | grep -Eq -- '--skip-sign'; then
    bloquear "cherri sem --skip-sign tenta assinar (e no Linux envia a terceiros). Use 'make build'."
  fi
fi

exit 0
