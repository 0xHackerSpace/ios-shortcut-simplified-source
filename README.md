# ios-shortcut-simplified-source

Atalhos do iPhone (Apple Shortcuts) escritos como código em [Cherri](https://cherrilang.org/), versionados no Git e compilados para `.shortcut`.

O primeiro atalho, `CyberPerson`, faz isto: você chama pela Siri, ele pede a pergunta por voz ou texto, envia por HTTPS/JSON autenticado ao gateway do CyberPerson e mostra a resposta. Pela Siri, a resposta também é falada.

```
Siri -> atalho (Cherri) -> HTTPS/JSON + Bearer -> gateway CyberPerson -> agente/Ollama -> resposta
```

Origem: issue #32 do repositório cyberPerson. Arquitetura em [docs/arquitetura.md](docs/arquitetura.md), contrato em [docs/contrato-api.md](docs/contrato-api.md), segurança e entrega em [docs/seguranca-entrega.md](docs/seguranca-entrega.md).

## Estrutura

| Caminho | O que é |
|---|---|
| `shortcuts/*.cherri` | Código-fonte dos atalhos |
| `build/` | Saída do build (ignorada pelo Git) |
| `docs/` | Arquitetura, contrato HTTP e análise de segurança/entrega |
| `.github/workflows/ci.yml` | CI: busca de segredos, lint dos workflows, build sem assinatura |

## Compilar

Requer o `cherri` (v3.0.0) no `PATH`: release em <https://github.com/electrikmilk/cherri/releases> (confira o sha256) ou `brew install electrikmilk/cherri/cherri` no macOS.

```bash
make build    # build/<nome>.shortcut, SEM assinatura
make lint     # actionlint + gitleaks (precisam estar instalados)
make check    # lint + build
```

O `make build` passa `--skip-sign` de propósito. Um atalho sem assinatura não é importado pelo iPhone (comportamento esperado do iOS, não verificado neste projeto). A assinatura é um passo separado, feito pelo mantenedor (abaixo).

## Baixar, assinar e instalar

O método de assinatura ainda é decisão do mantenedor (issue #3, `docs/seguranca-entrega.md` §2.2). Os passos abaixo não foram executados pelo squad.

### 1. Baixar o `.shortcut` sem assinatura

Cada push na `main` (e cada PR) gera o artefato `shortcuts-unsigned` no CI, guardado por **7 dias**. Ele traz `cyberperson.shortcut` e `SHA256SUMS`.

```bash
gh run list --workflow ci --branch main --status success --limit 1   # pega o ID do último run verde
gh run download <ID> -n shortcuts-unsigned -D cyberperson-unsigned
cd cyberperson-unsigned
sed 's|build/||' SHA256SUMS | sha256sum -c -                        # precisa dizer "cyberperson.shortcut: OK"
```

Sem o `gh`: no GitHub, abra **Actions > ci >** o último run verde da `main` **> Artifacts > shortcuts-unsigned** (vem em `.zip`). Se o artefato expirou, rode o workflow de novo ou compile com `make build`.

### 2. Assinar

**Opção A, Mac (recomendada).** Assine o arquivo baixado direto com a ferramenta do macOS (é o mesmo comando que o cherri v3.0.0 usa em `signing.go`). Nada sai da máquina além do que o próprio macOS faz com o seu Apple ID.

```bash
shortcuts sign -i cyberperson.shortcut -o CyberPerson.shortcut -m people-who-know-me
```

- `-m people-who-know-me` (padrão do cherri) serve para importar nos seus aparelhos e nos dos seus contatos. `-m anyone` gera um atalho que qualquer pessoa importa; use só se precisar. (Comportamento dos dois modos segundo a Apple, **não verificado** neste projeto.)
- Não use `cherri shortcuts/cyberperson.cherri` sem `--skip-sign` para assinar: se o `shortcuts sign` falhar, o cherri **cai para um serviço remoto** e envia o atalho a terceiros.
- Se o `shortcuts sign` falhar no Mac, pare e registre o erro na issue #3.

**Opção B, runner macOS no CI (não verificada).** O job `assinar` roda em push de tag `v*`, ou à mão sobre uma tag (`gh workflow run ci.yml --ref v1.2.3`, ou **Actions > ci > Run workflow** escolhendo a tag). Disparo sobre branch, como `--ref main`, é barrado pelo environment `assinatura`, que só aceita tags `v*`. O job `assinar` roda `shortcuts sign --mode anyone` e publica o artefato `shortcuts-signed` (7 dias), com o próprio `SHA256SUMS`. Ainda não se sabe se a assinatura funciona sem Apple ID no runner; veja `docs/seguranca-entrega.md` §2.2.

**Opção C, HubSign (RoutineHub), só se o mantenedor escolher.** Funciona no Linux, mas envia o atalho inteiro a um terceiro e exige uma chave de API do RoutineHub:

```bash
cherri shortcuts/cyberperson.cherri --hubsign --routinehub-api-key=<SUA_CHAVE>
```

- A chave vai como argumento: aparece na lista de processos e pode ficar no histórico do shell. Não a cole em issue, PR nem commit.
- O serviço pode devolver um atalho diferente do enviado; o cherri só confere se o arquivo parece assinado.
- O hook `guarda-comandos` do Claude Code bloqueia esse comando de propósito: rode à mão.

As opções B (runner macOS no CI) e D (`shortcut-signing-server` próprio) estão em `docs/seguranca-entrega.md` §2.2.

### 3. Instalar no iPhone

1. Transfira o `CyberPerson.shortcut` **assinado** para o iPhone (AirDrop, Arquivos ou iCloud Drive).
2. Abra o arquivo e toque em **Adicionar Atalho**.
3. Responda às perguntas de importação: **URL HTTPS do gateway** (precisa começar com `https://`) e **token**. Elas não ficam no código-fonte.
4. Diga "E aí Siri, CyberPerson" ou rode pelo app Atalhos. Na primeira execução o iOS pede permissão para acessar o domínio do gateway.
5. Registre a versão do iOS e o resultado na issue #3.

Para trocar URL ou token, apague o atalho e importe de novo, ou edite as ações **Texto** do início dele no app Atalhos.

Depois de preenchido, o atalho guarda o token no aparelho. **Não compartilhe o atalho instalado.** Para distribuir, compartilhe o `.shortcut` limpo gerado pelo build.

## Limites

- Sem root, sem automação livre de outros apps, sem execução contínua em segundo plano. As ações disponíveis mudam com a versão do iOS, o aparelho e as permissões.
- O gateway precisa de um certificado TLS confiável pelo iPhone. Um certificado autoassinado do homelab só funciona com um perfil de CA instalado no aparelho.
- O app Atalhos não expõe o status HTTP de forma simples. Por isso os erros vêm no corpo JSON (ver contrato).
- A Siri só dispara o atalho. Ela não é substituída pelo CyberPerson.
- App Intents/Swift ficam para avaliação futura.

## Estado

O atalho `CyberPerson` compila no CI (cherri v3.0.0, sem assinatura) e o artefato `shortcuts-unsigned` traz o `.shortcut` e o `SHA256SUMS`. Ainda **não foi assinado nem testado no iPhone**; o contrato ainda não está implementado no gateway.

## Licença

Ainda não definida (pendente de decisão).
