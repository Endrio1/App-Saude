# Backend — APP Saúde

API REST em Node.js, TypeScript e Express. O PostgreSQL com PostGIS armazena o catálogo de unidades e os serviços e vacinas associados. O app móvel consulta o catálogo municipal para atualizar seu cache local; a orientação por sintomas do app é processada no aparelho.

## Requisitos

- Node.js e npm.
- Docker com Docker Compose.

## Configurar e iniciar

Na pasta `backend`:

```bash
cp .env.example .env
docker compose up -d postgres
npm install
npm run db:setup
npm run dev
```

O `.env` deve conter `DATABASE_URL`. O exemplo acompanha as credenciais padrão do serviço PostgreSQL definido em `docker-compose.yml`. `npm run db:setup` gera o Prisma Client, sincroniza o esquema e executa o seed. O servidor inicia por padrão na porta `3000`; confira o status em `http://localhost:3000/health`.

## Rotas

| Método | Rota | Uso |
|---|---|---|
| `GET` | `/health` | Estado do servidor |
| `GET` | `/api/units/catalog` | Catálogo de unidades de Santarém com suporte a ETag e resposta `304` quando não há alterações |
| `GET` | `/api/units/nearby` | Busca por coordenadas e filtros; parâmetros `latitude`, `longitude`, `radiusKm`, `tipo`, `search` e `limit` |
| `GET` | `/api/units/:id` | Detalhes de unidade, serviços e vacinas associadas |
| `GET` | `/api/guidance/symptoms` | Catálogo de sintomas disponível na API |
| `POST` | `/api/guidance/evaluate` | Avaliação de sintomas pela API, para clientes que usem esse endpoint |
| `GET` | `/api/catalog/vaccines` | Catálogo de vacinas |
| `GET` | `/api/catalog/vaccines/:id/units` | Unidades associadas a uma vacina |
| `GET` | `/api/catalog/services` | Catálogo de serviços |
| `GET` | `/api/catalog/services/:id/units` | Unidades associadas a um serviço |

O app móvel atual faz a recomendação com seus próprios dados locais e não envia sintomas ao endpoint de avaliação.

## Dados e privacidade

O banco contém informações sobre estabelecimentos de saúde, serviços e vacinas; não contém contas de usuários nem prontuários. As requisições são registradas sem seus corpos. Para configuração local, mantenha credenciais em `backend/.env`, arquivo ignorado pelo Git, e use `backend/.env.example` como modelo. Não inclua senhas ou chaves em commits.
