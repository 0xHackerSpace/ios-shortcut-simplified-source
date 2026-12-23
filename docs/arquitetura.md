# Arquitetura

```mermaid
flowchart TD
    U[Usuário] --> S[Siri / Botão de Ação / NFC]
    S --> C[Atalho compilado do Cherri]
    C <-->|HTTPS / JSON + Bearer| G[Gateway do agente CyberPerson]
    G --> L[Ollama / modelo]
    G --> T[Tool registry / MCP / APIs]
    C --> D[Ações nativas do iOS, só a lista autorizada]
    C --> R[Resposta visual ou falada]
```

## Papéis

- **iPhone (atalho):** cliente fino. Captura a pergunta, chama o gateway e mostra a resposta. Executa no aparelho só as ações de uma lista autorizada. As sensíveis pedem confirmação (`alert`/menu) antes.
- **Gateway CyberPerson:** único ponto exposto. Autentica, autoriza por ação, limita taxa e repassa ao agente. Serviços locais (Ollama, MCP) nunca ficam expostos diretamente.
- **Repositório:** fonte única dos atalhos. O build gera `.shortcut` sem assinatura. A assinatura é um passo controlado (ver `seguranca-entrega.md`).

## Fluxo do atalho `CyberPerson`

1. A Siri (ou o app Atalhos) dispara o atalho pelo nome.
2. `prompt` pede a pergunta. Pela Siri, isso vira ditado.
3. `jsonRequest` faz `POST` na URL configurada, com `Authorization: Bearer <token>`.
4. A resposta JSON é lida (`getDictionary`/`getValue`). Sem o campo `resposta`, o atalho mostra o erro e para.
5. `show` mostra a resposta. Pela Siri, ela também é falada.

## Ações do iPhone: lista autorizada (proposta)

| Ação | Sensível | Regra |
|---|---|---|
| Perguntar ao agente | não | livre |
| Ler bateria, modelo, versão do iOS | não | livre |
| Ler localização | sim | confirmação a cada uso e permissão do iOS |
| Lanterna, volume, brilho | não | livre |
| Mensagens, Mail, calendário, contatos | sim | confirmação, e o texto final é mostrado antes de enviar |

O gateway nunca manda o atalho executar uma ação arbitrária: só um identificador da lista, que o atalho mapeia para um ramo fixo.

## Fora do escopo agora

- App Swift com App Intents (avaliar depois do MVP).
- Automações por evento (NFC, Wi-Fi, horário). No iOS 26 elas são configuradas no editor nativo e apenas chamam o atalho.
