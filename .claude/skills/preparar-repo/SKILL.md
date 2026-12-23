---
name: preparar-repo
description: Cria no GitHub, de forma idempotente, os labels e milestones que o squad do ios-shortcut-simplified-source usa (tipo, status, papel, prioridade, aprovado, precisa-humano; milestones v0.1.0 e v0.2.0). Use na primeira rodada do squad, quando faltar label ou milestone, ou quando o usuário pedir "prepara o repo".
---

# Preparar o repositório

Rode o script da skill a partir da raiz do repo:

```bash
bash .claude/skills/preparar-repo/preparar.sh
```

- Labels: `gh label create --force`, então rodar de novo só atualiza cor e descrição.
- Milestones: o script cria só os que ainda não existem (busca por título, inclusive fechados).
- Não mexe em proteção de branch, segredos nem configurações do repo. Isso é do mantenedor: abra uma issue `precisa-humano` com a proposta de `docs/seguranca-entrega.md` §3, se ainda não houver.

Depois confira:

- `gh label list --limit 100`
- `gh api repos/{owner}/{repo}/milestones?state=all --jq '.[].title'`
