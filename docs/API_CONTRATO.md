# Contrato da API do Explora+

O app Flutter já está pronto para consumir esta API. Como nenhum backend foi
enviado, estes endpoints foram definidos como **contrato de referência**: o
servidor precisa responder neste formato (ou o app deve ser ajustado ao
formato do seu servidor — veja `lib/services/`).

## Endereço do servidor

Padrão: `http://localhost:3000`. Para trocar, sem editar código:

```
flutter run --dart-define=API_BASE_URL=https://api.seudominio.com
```

| Onde o app roda          | Endereço para acessar o PC               |
|--------------------------|-------------------------------------------|
| Windows / macOS / Linux  | `http://localhost:3000`                   |
| Emulador Android         | `http://10.0.2.2:3000`                    |
| Celular físico           | `http://IP-DO-SEU-PC:3000` (mesma rede)   |
| Produção                 | sempre `https://`                         |

Se o servidor não responder em 8 s, o app mostra eventos de demonstração
(com aviso e botão "Tentar novamente").

## Erros

Qualquer resposta fora de 2xx deve trazer JSON com a mensagem para o usuário:

```json
{ "mensagem": "Texto legível em português." }
```

## Eventos

### `GET /eventos`  → `200`

Array JSON (ou `{ "eventos": [...] }`). Campos de cada evento:

| Campo        | Tipo            | Obrigatório | Observação                                   |
|--------------|-----------------|-------------|----------------------------------------------|
| `id`         | string/número   | sim         | usado para os favoritos                      |
| `nome`       | string          | sim         |                                              |
| `local`      | string          | sim         | ex.: `"São Paulo - SP"`                      |
| `categoria`  | string          | sim         | Música, Gastronomia, Shows, Esportes, Cultura|
| `data`       | string          | sim         | `2026-12-15` (ISO) ou `15/12/2026`           |
| `horario`    | string          | não         | ex.: `"14:00 - 22:00"`                       |
| `preco`      | número/string   | não         | `0` vira "Grátis"; número vira `R$ 60,00`    |
| `descricao`  | string          | não         |                                              |
| `latitude`   | número          | não         | sem lat/long o evento não aparece no mapa    |
| `longitude`  | número          | não         |                                              |
| `destaque`   | boolean         | não         | `true` aparece em "Eventos Destaque"         |

## Autenticação

### `POST /auth/register`

Corpo: `{ "nome": "...", "email": "...", "senha": "..." }`

- `201`/`200` → `{ "token": "<jwt>", "usuario": { "id": "1", "nome": "...", "email": "..." } }`
- `409` → e-mail já cadastrado
- `400`/`422` → dados inválidos (com `mensagem`)

### `POST /auth/login`

Corpo: `{ "email": "...", "senha": "..." }`

- `200` → mesmo formato do cadastro
- `401` → e-mail ou senha incorretos

### `GET /auth/me`

Cabeçalho: `Authorization: Bearer <token>`

- `200` → `{ "usuario": { ... } }` (ou o objeto do usuário direto)
- `401` → token inválido/expirado (o app encerra a sessão)

O app chama `/auth/me` em segundo plano ao abrir; falhas de rede são
ignoradas para o app continuar funcionando offline.

## Requisitos do servidor

- Guardar senhas com hash forte (bcrypt/argon2), nunca em texto puro.
- Usar HTTPS em produção (a senha trafega no corpo da requisição).
- Para Flutter **Web**: habilitar CORS para a origem do app.
