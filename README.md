# APP Saúde

Aplicativo informativo de saúde pública dedicado a **Santarém, Pará**. O app móvel é feito em Flutter e apresenta unidades de saúde no mapa e em listas, além de orientar o usuário sobre sintomas com dados incluídos no próprio aplicativo.

O app não faz diagnósticos, agendamentos nem encaminhamentos oficiais. Em uma emergência, ligue para o SAMU pelo **192**.

## Como o aplicativo funciona

- **Unidades de Santarém:** o catálogo inicial acompanha o app em `mobile/assets/santarem_units.json` e é salvo no aparelho. Ao abrir o app, ele consulta `GET /api/units/catalog`; usa ETag para baixar dados somente quando há alterações. Se não houver conexão, o catálogo local continua disponível.
- **Mapa e busca:** localização, distância, filtros e busca são processados no aparelho usando o catálogo armazenado.
- **Orientação por sintomas:** categorias e regras ficam em `mobile/assets/symptoms.json`; a comparação com as unidades locais é feita no aparelho. Os sintomas selecionados não são enviados ao backend.
- **Perfil:** o nome opcional é guardado localmente no aparelho. Não há conta nem login.
- **Nome no Android:** o rótulo exibido na gaveta de aplicativos é **APP Saúde**.

## Tecnologias

- Aplicativo: Flutter e Dart.
- API: Node.js, TypeScript e Express.
- Banco de dados: PostgreSQL com PostGIS, acessado pelo Prisma.
- Mapa Android: Google Maps SDK for Android.

## Estrutura

```text
backend/
  prisma/             Esquema, seed e dados usados pelo banco
  src/                API, controladores e serviços
mobile/
  android/            Configuração Android e integração com Maps SDK
  assets/             Catálogo de unidades e sintomas incluídos no app
  lib/screens/        Mapa, sintomas, orientação, perfil e unidades
  lib/services/       Catálogo local, orientação local e acesso à API
```

## Executar o backend

Pré-requisitos: Node.js, npm e Docker com Docker Compose.

```bash
cd backend
cp .env.example .env
docker compose up -d postgres
npm install
npm run db:setup
npm run dev
```

A API fica em `http://localhost:3000`; verifique `http://localhost:3000/health`. O comando `db:setup` gera o cliente Prisma, cria as tabelas e popula o banco.

## Executar o aplicativo Android

Pré-requisitos: Flutter SDK e Android SDK configurados, mais uma chave válida do Google Maps.

1. Em `mobile/android/local.properties`, preserve a configuração `sdk.dir` criada pelo Android SDK e acrescente:

   ```properties
   mapsApiKey=SUA_CHAVE_DO_MAPS
   ```

   Esse arquivo é local e ignorado pelo Git. A chave também pode ser fornecida pela variável de ambiente `MAPS_API_KEY` ao iniciar o Flutter. Restrinja-a no Google Cloud ao Maps SDK for Android, ao identificador `com.example.app_saude` e aos certificados SHA-1 usados no desenvolvimento e na distribuição.

2. Instale as dependências e inicie o app:

   ```bash
   cd mobile
   flutter pub get
   flutter run
   ```

No emulador Android, a URL padrão da API é `http://10.0.2.2:3000/api`. Em um aparelho físico, informe em **Configurações e privacidade** a URL do computador na rede local, por exemplo `http://192.168.1.50:3000/api`.

## Privacidade

O nome do perfil fica no armazenamento local do aparelho. A seleção de sintomas e a orientação são processadas localmente e não são registradas pelo app. A localização é usada no aparelho para calcular distâncias e ordenar unidades. O catálogo de unidades é consultado no servidor para atualização, sem enviar a localização do usuário.

Não versione `backend/.env`, `mobile/android/local.properties`, arquivos de assinatura Android ou chaves privadas. Use `backend/.env.example` como modelo de configuração.
