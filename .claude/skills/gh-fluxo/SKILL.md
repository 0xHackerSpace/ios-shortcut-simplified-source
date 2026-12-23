---
name: gh-fluxo
description: Ciclo de trabalho no GitHub do squad do ios-shortcut-simplified-source — issue -> branch -> commit -> PR -> review -> merge -> fechamento, com os comandos gh exatos para labels, milestones, comentários e vereditos. Use ao pegar uma issue, abrir, revisar ou mergear um PR, ou quando não souber qual label ou status aplicar.
---

# Fluxo issue -> PR -> merge

As regras (quem aprova, quando mergear, labels) estão no `CLAUDE.md`. Aqui estão os comandos. Todo comentário começa com `[<papel>]`.

## Issue

```bash
gh issue create --title "feat(atalho): ..." --body-file - \
  --label "tipo:feat,status:a-fazer,papel:dev-cherri,prioridade:media" \
  --milestone "v0.1.0 - compila no CI" <<'MD'
## Contexto
## Critérios de aceite
- [ ] ...
MD
gh issue list --label status:a-fazer --milestone "v0.1.0 - compila no CI"
gh issue edit <N> --remove-label status:a-fazer --add-label status:em-andamento
gh issue comment <N> --body "[dev-cherri] começando: ..."
```

## Branch e commit

```bash
git switch main && git pull --ff-only
git switch -c feat/<N>-<slug>
git add <arquivos> && git commit -m "feat(atalho): ..."
git push -u origin feat/<N>-<slug>
```

Nunca `--force`, `-f`, `--no-verify`, push direto na `main` nem `git reset --hard`.

## PR

```bash
gh pr create --base main --title "feat(atalho): ..." --body-file - \
  --label "tipo:feat,status:em-revisao" --milestone "v0.1.0 - compila no CI" <<'MD'
Closes #<N>
...
MD
gh issue edit <N> --remove-label status:em-andamento --add-label status:em-revisao
```

## Review (mesma conta, então sem `--approve`)

```bash
gh pr diff <N>
gh pr checks <N>
gh run view <run-id> --log-failed
gh pr comment <N> --body "[qa-revisor] shortcuts/x.cherri:12: ... -> ..."
gh pr review <N> --comment --body "[qa-revisor] VEREDITO: APROVADO ..."
gh pr edit <N> --add-label aprovado:qa
gh pr edit <N> --add-label mudancas-pedidas --remove-label aprovado:qa      # se pedir mudanças
```

Depois de um commit novo, o autor remove `aprovado:qa`, `aprovado:seguranca` e `mudancas-pedidas`, e pede novo review.

## Merge (só o tech-lead)

```bash
gh pr view <N> --json labels,commits,reviews,files
gh pr checks <N>
gh pr merge <N> --squash --delete-branch
```

Se a proteção de branch recusar: `gh pr edit <N> --add-label precisa-humano` e um comentário. Nunca `--admin`.

## Milestones

```bash
gh api repos/{owner}/{repo}/milestones?state=all --jq '.[] | "\(.number) \(.state) \(.title) abertas=\(.open_issues)"'
gh api repos/{owner}/{repo}/milestones/<n> -X PATCH -f state=closed
```

Mantenha o caminho `repos/...` logo depois de `gh api`: é assim que a permissão do `settings.json` casa.

## Bloqueio

```bash
gh issue edit <N> --add-label "status:bloqueado,precisa-humano"
gh issue comment <N> --body "[<papel>] bloqueado: <motivo>. Opções: 1) ... 2) ..."
```
