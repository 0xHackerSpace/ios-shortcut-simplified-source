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

O `make build` passa `--skip-sign` de propósito. Um atalho sem assinatura não é importado pelo iPhone (comportamento esperado do iOS, não verificado neste projeto). A assinatura é um passo separado:

- **No Mac (recomendado):** `cherri shortcuts/cyberperson.cherri` assina com `shortcuts sign` do macOS e não envia nada a terceiros.
- **No Linux:** o cherri só assina enviando o atalho a um serviço externo (HubSign/RoutineHub ou um `--signing-server`). Ainda falta decidir isso, ver `docs/seguranca-entrega.md`.

## Instalar no iPhone

1. Assine o `.shortcut` (acima) e transfira para o iPhone (AirDrop, Arquivos ou iCloud Drive).
2. Abra o arquivo e toque em **Adicionar Atalho**.
3. Responda às perguntas de importação: **URL HTTPS do gateway** e **token**. Elas não ficam no código-fonte.
4. Diga "E aí Siri, CyberPerson" ou rode pelo app Atalhos. Na primeira execução o iOS pede permissão para acessar o domínio do gateway.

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
