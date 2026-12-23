# Segurança

## Como reportar

Não abra issue pública com detalhes de vulnerabilidade, tokens ou URLs privadas. Use o **Private vulnerability reporting** do GitHub (aba Security do repositório) ou fale direto com o mantenedor (@IanOliv).

## Escopo

- Código dos atalhos em `shortcuts/`.
- Workflows e configuração de CI em `.github/`.
- O contrato do gateway em `docs/contrato-api.md`. A implementação do gateway fica no CyberPerson, fora deste repositório.

## Regras do projeto

- Nenhum segredo no repositório: URL e token entram pelas perguntas de importação do atalho, no aparelho.
- Atalho compilado ou assinado não é versionado (`*.shortcut` no `.gitignore`).
- Toda mudança entra por PR com CI verde. A análise completa está em `docs/seguranca-entrega.md`.

## Se um token vazar

1. Revogue o token no gateway e gere outro.
2. Reimporte o atalho no iPhone com o token novo.
3. Se o vazamento passou pelo Git, reescrever o histórico não basta: o token já deve ser tratado como exposto. Revogue e registre o incidente.
