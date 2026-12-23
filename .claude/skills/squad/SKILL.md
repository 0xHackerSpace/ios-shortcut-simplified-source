---
name: squad
description: Conduz uma rodada do squad de agentes do ios-shortcut-simplified-source (tech-lead, dev-cherri, devsecops, qa-revisor, release) a partir da sessão principal — planeja issues e milestones, distribui o trabalho, revisa, mergeia e gera release, até o atalho ficar instalável. Use quando o usuário pedir "roda o squad", "próxima rodada", "faz o squad trabalhar" ou "toca o projeto".
---

# Rodada do squad

Subagente não lança subagente: é você, na sessão principal, quem chama cada papel com a ferramenta Agent (`subagent_type` = nome do agente). Os agentes não veem esta conversa, então cada prompt leva o número da issue ou do PR e o que se espera.

## 0. Pré-requisitos (uma vez)

- `gh auth status` ok e `gh repo view` respondendo.
- A `main` existe no remoto: `git ls-remote --heads origin main`. Se vier vazio, o primeiro push da `main` (`git push -u origin main`) é feito uma vez pela sessão principal, com autorização do mantenedor. O hook `guarda-comandos` só libera push na `main` nesse caso.
- Labels e milestones existem: `gh label list --search status:` não vazio. Se faltarem, rode a skill `preparar-repo`.

## 1. Planejar

Chame o `tech-lead`: "planeje/trie a próxima rodada rumo ao milestone aberto mais antigo; devolva o trabalho por papel".

## 2. Executar

Para cada issue `status:a-fazer` devolvida, chame o papel do label `papel:*`:

- `dev-cherri` para atalho e docs;
- `devsecops` para CI e segurança.

Issues que mexem nos mesmos arquivos (por exemplo, o mesmo `.cherri`) vão em sequência; as independentes podem ir em paralelo. Rode no máximo 3 agentes ao mesmo tempo.

## 3. Revisar

Para cada PR `status:em-revisao` sem veredito novo:

- chame o `qa-revisor`;
- chame também o `devsecops` se o PR tocar `shortcuts/`, `.github/`, `Makefile`, `.claude/` ou os docs de segurança e contrato.

Os dois podem rodar em paralelo. Se vier `mudancas-pedidas`, volte o PR ao autor (passo 2) e revise de novo. Limite: 2 voltas por PR. Na terceira, aplique `precisa-humano`.

## 4. Mergear

Chame o `tech-lead`: "confira e mergeie os PRs aprovados; feche o milestone se esvaziou".

## 5. Release

Se o `tech-lead` fechou um milestone, chame o `release`.

## 6. Repetir ou parar

Repita de 1 a 5 até:

- não haver issue `status:a-fazer` sem `precisa-humano`; ou
- 5 rodadas nesta sessão; ou
- tudo o que resta depender do mantenedor.

## Relatório final (curto, para ler no celular)

- issues e PRs abertos, mergeados e bloqueados, com número;
- release criada, se houver;
- lista `precisa-humano`: o que o mantenedor precisa decidir ou fazer (ex.: método de assinatura, instalar no iPhone).

Nunca faça você mesmo o trabalho de um papel para pular a revisão. Nunca use `--admin`, push forçado ou assinatura remota.
