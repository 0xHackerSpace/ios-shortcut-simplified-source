#!/usr/bin/env bash
# PreToolUse (Bash): ao abrir PR, lembra do checklist. Não bloqueia, porque
# 'make check' depende de cherri, actionlint e gitleaks, que podem faltar na máquina.
set -euo pipefail

cmd="$(jq -r '.tool_input.command // empty')"
printf '%s' "$cmd" | grep -Eq '(^|[;&|(][[:space:]]*|[[:space:]])gh[[:space:]]+pr[[:space:]]+create([[:space:]]|$)' || exit 0

msg="Antes de abrir o PR: (1) rode 'make check'; se faltar cherri, actionlint ou gitleaks, escreva no corpo do PR que não rodou localmente e que o CI valida. (2) Use o template do PR e ligue a issue com 'Closes #N'. (3) Aplique os labels tipo:*, status:em-revisao e o milestone da issue. (4) Título em Conventional Commits."
jq -n --arg m "$msg" '{hookSpecificOutput: {hookEventName: "PreToolUse", additionalContext: $m}}'
