---
name: cherri-build
description: Compila os atalhos Cherri do repo (shortcuts/*.cherri -> build/*.shortcut) sem assinatura, confere checksums e explica a assinatura e a instalação no iPhone. Use ao implementar ou revisar um atalho, quando pedirem "compila o atalho", "roda o build" ou "make check", ou para entender por que o atalho não importa no iPhone.
---

# Build dos atalhos

## Compilar

```bash
command -v cherri && cherri --version   # esperado: v3.0.0 (a mesma do CI)
make build                              # build/<nome>.shortcut, com --skip-sign --derive-uuids
sha256sum build/*.shortcut
make check                              # actionlint + gitleaks + build, igual ao CI
```

- Sem `cherri` na máquina: não instale por conta própria. Peça ao mantenedor, ou deixe o job `build` do CI do PR validar (`gh pr checks <N>`). No PR, diga que o build local não rodou.
- Para instalar, a referência é a release oficial `v3.0.0` (`cherri_linux-x86_64.zip`), conferida com o sha256 que está em `.github/workflows/ci.yml` (`CHERRI_SHA256`).
- Erro de compilação: a mensagem do cherri aponta linha e coluna. Confira a ação em https://cherrilang.org/ (seção de ações e tipos) antes de trocar a sintaxe.

## Regras

- Chame `cherri` direto sempre com `--skip-sign`. O hook `guarda-comandos` bloqueia o comando sem essa flag, ou com `--routinehub-api-key` ou `--signing-server`: no Linux isso envia o atalho a terceiros.
- `build/`, `*.shortcut` e `*.plist` nunca são versionados.
- Não use `cherri --install` (pacotes) sem política de fixar commit.

## Assinar e instalar (passos do mantenedor)

O iPhone só importa atalho assinado. A assinatura é decisão pendente: veja `docs/seguranca-entrega.md` §2.2, e a recomendação é o Mac local. No Mac:

```bash
cherri shortcuts/<nome>.cherri   # assina com 'shortcuts sign' do macOS
```

Depois transfira o arquivo por AirDrop ou Arquivos, toque em **Adicionar Atalho** e responda URL e token. Isso fica como `precisa-humano` para o squad.
