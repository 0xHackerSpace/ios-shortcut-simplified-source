# Segurança e entrega (CI/CD e DevSecOps)

Análise inicial de como entregar atalhos instaláveis com segurança. Os itens marcados **[decisão]** dependem do mantenedor. Os marcados **[não verificado]** ainda não foram testados.

## 1. O que entregamos e onde mora o risco

| Peça | Risco principal |
|---|---|
| `shortcuts/*.cherri` | segredo ou URL privada escrita no código |
| `.shortcut` compilado | atalho adulterado entre o build e o iPhone |
| Assinatura | envio do atalho a terceiros, chave de API vazada |
| Gateway CyberPerson | exposição de serviços locais, token roubado, abuso |
| CI (GitHub Actions) | action comprometida, token do workflow com permissão demais |

## 2. Ameaças e mitigações

### 2.1 Vazamento de token no `.shortcut` distribuído

- **Ameaça:** o token vai parar no código, no `.shortcut` compilado ou num atalho compartilhado depois de configurado.
- **Mitigação:**
  - URL e token entram só pelas perguntas de importação (`#question`), com valor padrão vazio.
  - O `.shortcut` do build sai sem segredo, e `*.shortcut` fica no `.gitignore`.
  - O gitleaks roda no CI em todo o histórico.
  - Um token por aparelho, revogável, com expiração e escopo mínimo (ver `contrato-api.md`).
- **Risco residual:** depois de instalado, o token fica legível para quem abrir o atalho no iPhone. Compartilhar o atalho instalado pode levar o token junto. Ainda não se sabe se o iOS limpa as respostas de importação ao compartilhar **[não verificado]**. A regra é nunca compartilhar o atalho instalado.

### 2.2 Assinatura

O iOS só importa atalhos assinados (esperado, **[não verificado]** neste projeto). O que o cherri faz (lido no código-fonte, `signing.go` / `signing_service.go`, v3.0.0):

- **macOS:** assina localmente com `shortcuts sign`. Se falhar, **cai para um serviço de assinatura remoto**.
- **Linux:** sem `--skip-sign`, usa um serviço remoto: o HubSign (RoutineHub, exige `--routinehub-api-key=`) ou o servidor dado em `--signing-server=` ([scaxyz/shortcut-signing-server](https://github.com/scaxyz/shortcut-signing-server)). Sem chave, ele aborta e nada é enviado.
- O Playground (playground.cherrilang.org) também exporta assinado, mas o código vai para terceiros.

Consequências:

- O serviço remoto recebe o atalho inteiro. Hoje o atalho não tem segredo, mas qualquer texto embutido vai junto.
- O serviço remoto pode devolver um atalho diferente do enviado. O cherri só confere se o arquivo *parece* assinado.
- A chave do RoutineHub entra como argumento de linha de comando. Ela aparece na lista de processos e pode ficar no histórico do shell.

**[decisão] Como assinar:**

| Opção | Prós | Contras |
|---|---|---|
| A. Mac local (`shortcuts sign`) | nada sai da máquina, simples | precisa de um Mac, passo manual |
| B. Runner macOS no GitHub Actions | automatizado, gera attestation | custa minutos de macOS, e não se sabe se `shortcuts sign` funciona sem Apple ID logado **[não verificado]** |
| C. HubSign (RoutineHub) | funciona no Linux | atalho e chave enviados a terceiro |
| D. `shortcut-signing-server` próprio | controle total | precisa de um Mac servidor rodando |

Recomendação: **A** no MVP; avaliar **B** depois. Em qualquer opção, compile com `--skip-sign` e assine num passo separado, para o build nunca enviar nada sem querer.

### 2.3 Gateway

- Expor só o gateway, nunca Ollama, MCP ou Postgres.
- HTTPS com certificado confiável, token Bearer, rate limit, limite de corpo e timeout.
- Autorização por ação: o gateway devolve só identificadores de uma lista fixa. O atalho nunca executa comando vindo do servidor.
- A pergunta pode ter dados pessoais. Decidir retenção e o que vai para os logs **[decisão]**.

### 2.4 Cadeia de suprimentos

- **Actions fixadas por SHA de commit**, com a tag em comentário: `actions/checkout` v7.0.1 e `actions/upload-artifact` v7.0.2. O Dependabot (`.github/dependabot.yml`) abre PR semanal para atualizá-las.
- **Ferramentas do CI** (cherri v3.0.0, gitleaks 8.30.1, actionlint 1.7.12) são baixadas da release oficial e conferidas com `sha256sum -c`. Os hashes vêm do digest da release (cherri) e do `checksums.txt` oficial (gitleaks, actionlint). O Dependabot **não** atualiza esses valores: troque versão e hash juntos, à mão, em PR.
- Usamos o binário do gitleaks e não a `gitleaks-action`, porque a action exige licença para repositórios de organização (conforme o README dela, **[não verificado]** para este caso).
- **Pacotes Cherri** (`--install`, baseados em repositório Git): não usar até haver política de fixar commit e revisar o código.
- O cherri é GPL-2.0. Usá-lo como ferramenta de build não obriga a licença deste repositório, mas confirme **[decisão]**.

### 2.5 CI (GitHub Actions)

- `permissions: contents: read` no topo. Nenhum job escreve no repositório.
- `persist-credentials: false` no checkout.
- Só o gatilho `pull_request`, nunca `pull_request_target`. Assim, PRs de fork não recebem segredos.
- Nenhum segredo no CI hoje. Se a assinatura entrar no CI, use um `environment` protegido com aprovação manual, só em tags.
- `timeout-minutes` e `concurrency` em todos os jobs.

## 3. Proteção de branch e revisão

Configuração proposta para `main` **[decisão]**. Ainda não aplicada: em repositório privado de organização, alguns recursos dependem do plano do GitHub **[não verificado]**.

- PR obrigatório, sem push direto nem force-push e sem apagar a branch.
- Checks obrigatórios: `segredos`, `lint`, `build`.
- Ao menos 1 aprovação e revisão do CODEOWNER (`@IanOliv`). Aprovações caem quando chegam commits novos.
- Histórico linear (squash merge) e commits no padrão Conventional Commits.
- Secret scanning e push protection, se o plano permitir **[não verificado]**.

**Conflito a resolver [decisão]:** está planejado que agentes abram e mergeiem PRs. Com um único CODEOWNER e revisão obrigatória, um agente que usa a mesma conta não pode aprovar o próprio PR. Opções:

1. O mantenedor aprova e os agentes só fazem o merge.
2. Uma conta ou GitHub App separada para os agentes, com revisão humana obrigatória para `shortcuts/` e `.github/`.
3. Afrouxar a revisão (não recomendado).

## 4. Releases

Plano, ainda sem workflow de release, porque depende da decisão de assinatura:

1. Tag `vX.Y.Z` em `main` (só por quem tem permissão; proteção de tags).
2. Build reprodutível: `--derive-uuids` gera UUIDs determinísticos. Conferir se o mesmo código gera o mesmo arquivo **[não verificado]**.
3. Assinatura pela opção escolhida em 2.2.
4. Publicar `.shortcut` assinado com `SHA256SUMS`.
5. Attestation de proveniência (`actions/attest-build-provenance`) se o build e a assinatura rodarem no CI. Em repositório privado, isso depende do plano **[não verificado]**.
6. Antes de importar, conferir o sha256 do arquivo baixado.

## 5. Plano de CI/CD

| Etapa | Gatilho | Estado |
|---|---|---|
| Varredura de segredos (gitleaks, histórico inteiro) | push em `main` e PR | ativo, verde |
| Lint dos workflows (actionlint) | push em `main` e PR | ativo, verde |
| Build sem assinatura + `SHA256SUMS` + artefato (7 dias) | push em `main` e PR | ativo, verde; falha se nenhum `.shortcut` for gerado |
| Atualização das actions (Dependabot) | semanal | criado |
| Assinatura e release com attestation | tag | pendente de decisão |
| Teste no aparelho (checklist manual no PR) | por PR que muda atalho | template de PR |

O teste real só acontece no iPhone. Cada PR que muda um atalho registra a versão do iOS em que foi testado, ou diz que não foi testado.

## 6. Pendências

- [ ] **[decisão]** Método de assinatura (2.2). Sem isso, nada é instalável.
- [ ] **[decisão]** Licença do repositório.
- [ ] **[decisão]** Modelo de revisão com agentes (seção 3).
- [ ] **[decisão]** Retenção e logs das perguntas no gateway.
- [ ] Aplicar proteção de branch, secret scanning e private vulnerability reporting no GitHub.
- [x] Compilar `shortcuts/cyberperson.cherri` pela primeira vez (CI, sem assinatura).
- [ ] Assinar e testar no iPhone.
- [ ] Implementar o endpoint do contrato no gateway CyberPerson.
