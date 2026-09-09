# Backend - Orientação em Saúde SUS

API REST construída em **Node.js + TypeScript + Express** com **PostgreSQL + PostGIS + Prisma ORM** para orientação e localização inteligente de Unidades de Saúde do SUS (UBS, UPAs e Hospitais).

## 🔒 Princípios de Privacidade & Regras Clínicas
- **Zero armazenamento de dados pessoais ou clínicos**: O backend não possui tabelas de usuários, prontuários, agendamentos ou histórico de consultas.
- **Caráter puramente informativo**: O sistema utiliza matriz de estratificação de gravidade (Atenção Básica vs Urgência vs Emergência SAMU 192) para indicar a porta de entrada adequada do SUS, sempre exibindo aviso de que não substitui consulta médica.
- **Consultas Geoespaciais com PostGIS**: Ordenação de unidades mais próximas por distância esférica real calculada no banco de dados.

## 🚀 Como Executar

### 1. Iniciar Banco de Dados PostgreSQL com PostGIS
Utilize o Docker Compose fornecido na pasta `backend`:
```bash
docker-compose up -d postgres
```

### 2. Instalar Dependências e Executar Migrações
```bash
npm install
npm run prisma:generate
npx prisma db push
npm run prisma:seed
```

### 3. Iniciar o Servidor em Modo de Desenvolvimento
```bash
npm run dev
```
A API estará acessível em `http://localhost:3000`.

## 📡 Endpoints da API

| Método | Rota | Descrição |
|---|---|---|
| `GET` | `/health` | Status de saúde da API |
| `GET` | `/api/guidance/symptoms` | Lista de sintomas agrupados por categoria |
| `POST` | `/api/guidance/evaluate` | Avaliação de sintomas e recomendação da unidade mais adequada |
| `GET` | `/api/units/nearby` | Busca de unidades próximas via PostGIS (`latitude`, `longitude`, `radiusKm`, `type`) |
| `GET` | `/api/units/:id` | Detalhes de uma unidade específica com serviços e vacinas |
| `GET` | `/api/catalog/vaccines` | Lista de vacinas do SUS |
| `GET` | `/api/catalog/vaccines/:id/units` | Unidades que possuem a vacina |
| `GET` | `/api/catalog/services` | Lista de serviços oferecidos no SUS |
| `GET` | `/api/catalog/services/:id/units` | Unidades que oferecem o serviço |
