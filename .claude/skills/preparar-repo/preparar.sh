#!/usr/bin/env bash
# Cria labels e milestones do squad. Idempotente. Use a partir da raiz do repo.
set -euo pipefail

label() { gh label create "$1" --color "$2" --description "$3" --force >/dev/null && echo "label: $1"; }

label tipo:feat        1d76db "Funcionalidade nova"
label tipo:fix         d73a4a "Correção"
label tipo:docs        0075ca "Documentação"
label tipo:ci          5319e7 "CI/CD"
label tipo:seguranca   b60205 "Segurança"
label tipo:chore       cfd3d7 "Manutenção"

label status:a-fazer      ededed "Pronta para alguém pegar"
label status:em-andamento fbca04 "Alguém está trabalhando"
label status:em-revisao   0e8a16 "PR aberto aguardando review"
label status:bloqueado    000000 "Parada; motivo no comentário"
label status:pronto       2ea44f "Concluída"

label papel:tech-lead  c5def5 "Agente tech-lead"
label papel:dev-cherri c5def5 "Agente dev-cherri"
label papel:devsecops  c5def5 "Agente devsecops"
label papel:qa         c5def5 "Agente qa-revisor"
label papel:release    c5def5 "Agente release"

label prioridade:alta  b60205 "Prioridade alta"
label prioridade:media fbca04 "Prioridade média"
label prioridade:baixa 0e8a16 "Prioridade baixa"

label aprovado:qa         0e8a16 "Veredito APROVADO do qa-revisor após o último commit"
label aprovado:seguranca  0e8a16 "Veredito APROVADO do devsecops após o último commit"
label mudancas-pedidas    d93f0b "Review pediu mudanças"
label precisa-humano      e99695 "Só o mantenedor resolve: decisão, assinatura, iPhone, segredo"

existentes="$(gh api 'repos/{owner}/{repo}/milestones?state=all&per_page=100' --jq '.[].title')"

milestone() {
  if printf '%s\n' "$existentes" | grep -Fxq "$1"; then
    echo "milestone já existe: $1"
  else
    gh api 'repos/{owner}/{repo}/milestones' -f title="$1" -f description="$2" >/dev/null
    echo "milestone criado: $1"
  fi
}

milestone "v0.1.0 - compila no CI" "O atalho CyberPerson compila sem assinatura no CI, revisado por QA e segurança."
milestone "v0.2.0 - instalavel no iPhone" "Assinatura decidida e feita, guia de instalação e teste no aparelho pelo mantenedor."
