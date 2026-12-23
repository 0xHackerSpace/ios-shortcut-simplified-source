# Contrato HTTPS/JSON (proposta v1)

Estado: proposta, não implementada no gateway e não testada no aparelho.

## Requisição

```
POST <URL configurada no atalho>      ex.: https://gateway.exemplo/v1/perguntar
Authorization: Bearer <token>
Content-Type: application/json
```

```json
{ "pergunta": "texto", "origem": "ios-shortcut", "versao": "1" }
```

| Campo | Tipo | Regra |
|---|---|---|
| `pergunta` | string | obrigatória, 1 a 2000 caracteres |
| `origem` | string | identifica o cliente nos logs |
| `versao` | string | versão do contrato usada pelo atalho |

## Resposta de sucesso

`200`, corpo:

```json
{ "resposta": "texto para mostrar/falar", "id": "req-uuid" }
```

## Resposta de erro

O app Atalhos não expõe o status HTTP de forma simples. Por isso o erro vem **sempre no corpo**, sem o campo `resposta`. O status HTTP fica correto mesmo assim, para logs e outros clientes.

```json
{ "erro": "nao_autorizado", "mensagem": "Token inválido ou expirado.", "id": "req-uuid" }
```

| HTTP | `erro` | Quando |
|---|---|---|
| 400 | `requisicao_invalida` | JSON inválido, `pergunta` vazia ou longa demais |
| 401 | `nao_autorizado` | token ausente, inválido ou revogado |
| 403 | `proibido` | token válido sem permissão para a ação |
| 413 | `muito_grande` | corpo acima do limite (ex.: 16 KiB) |
| 429 | `limite_excedido` | rate limit por token |
| 5xx | `indisponivel` | agente ou modelo fora do ar ou em timeout |

`mensagem` é curta, em pt-BR e própria para mostrar ao usuário. Nunca contém stack trace, caminhos internos nem o token.

## Autenticação e autorização

- Token opaco, aleatório (≥ 32 bytes), um por dispositivo. O gateway guarda só o hash.
- Revogável individualmente e com expiração (ex.: 90 dias, com rotação).
- Escopos por token: `perguntar` no MVP. Ações no aparelho ganham escopos próprios.
- Só HTTPS, com certificado confiável pelo iPhone. O gateway não aceita HTTP.
- Rate limit por token e timeout curto (o atalho espera a resposta).
- Logs registram `id`, origem, status e latência, nunca o token nem a pergunta completa (opcional, por decisão de privacidade).

## Versionamento

Uma mudança incompatível vira `/v2/...` e `versao: "2"`. O gateway mantém a v1 até todos os atalhos instalados serem atualizados.
