# 🏥 Orientação em Saúde SUS

Aplicativo informativo e educativo de orientação em saúde para **Android** (com arquitetura pronta para **iOS**), desenvolvido com **Flutter / Dart** no mobile, **Node.js + TypeScript + Express** no backend e **PostgreSQL + PostGIS + Prisma** no banco de dados.

---

## 📋 Proposta do Aplicativo
Ajudar o cidadão a descobrir onde encontrar o atendimento público de saúde mais adequado às suas necessidades (Unidade Básica de Saúde - UBS, Unidade de Pronto Atendimento - UPA 24h ou Hospital/SAMU 192), além de consultar estabelecimentos próximos, horários, vacinas disponíveis e serviços do SUS.

### 🛡️ Princípios de Privacidade e Diretrizes Legais
- **Sem cadastro ou login:** O aplicativo é de acesso livre, sem senhas, e-mails ou CPF.
- **Personalização 100% local:** O nome informado pelo usuário é guardado exclusivamente na memória do dispositivo (`SharedPreferences`) e nunca é enviado ao servidor.
- **Zero armazenamento de dados médicos:** Não há banco de prontuários, nem histórico clínico, nem persistência de sintomas avaliados no backend.
- **Caráter puramente informativo:** O aplicativo **não** realiza diagnósticos, **não** emite encaminhamentos oficiais e **não** realiza agendamentos com UBS ou UPA.
- **Aviso e disclaimer explícito:** Em todas as telas e resultados de orientação, o usuário é lembrado de que a ferramenta não substitui a avaliação médica presencial e que em emergências deve acionar o SAMU no 192.

---

## 🛠️ Stack Tecnológica

| Camada | Tecnologia | Descrição |
|---|---|---|
| **Mobile** | Flutter 3+ / Dart | Multiplataforma (Android e iOS), Material Design 3, Geolocator, URL Launcher |
| **Backend** | Node.js 20+ / TypeScript / Express | API REST estruturada, tipada, validação Zod, sem retenção de dados |
| **Banco de Dados** | PostgreSQL 16 + PostGIS | Consultas geoespaciais com cálculo esférico de distâncias (`ST_DistanceSphere`) |
| **ORM** | Prisma 5+ | Modelagem, migrações e seed com unidades, serviços e vacinas |
| **Infraestrutura** | Docker & Docker Compose | Containerização do PostgreSQL com PostGIS ativo e pronto para uso |

---

## 🏗️ Estrutura do Repositório

```text
App Saúde/
├── backend/
│   ├── docker-compose.yml        # PostgreSQL 16 com PostGIS pronto
│   ├── Dockerfile                # Build do container Node.js
│   ├── init-db.sql               # Habilitação das extensões PostGIS
│   ├── package.json              # Dependências e scripts npm
│   ├── tsconfig.json             # Configuração TypeScript
│   ├── prisma/
│   │   ├── schema.prisma         # Modelos (HealthUnit, Service, Vaccine)
│   │   └── seed.ts               # Dados reais de UBSs, UPAs, serviços e vacinas
│   └── src/
│       ├── config/database.ts    # Conexão Prisma Client
│       ├── data/                 # Catálogo de sintomas e sinais de alarme
│       ├── services/             # Lógica geoespacial PostGIS e triagem educativa
│       ├── controllers/          # Controllers REST (Guidance, Units, Catalog)
│       ├── routes/               # Rotas Express
│       └── server.ts             # Servidor HTTP Express com CORS e logs limpos
│
├── mobile/
│   ├── pubspec.yaml              # Dependências Flutter
│   ├── android/                  # Configuração nativa Android com permissões
│   └── lib/
│       ├── main.dart             # Inicialização e modal obrigatório de boas-vindas
│       ├── core/                 # Tema Material 3, constantes e URLs de API
│       ├── models/               # Modelos (HealthUnit, Symptom, GuidanceResult, etc.)
│       ├── services/             # ApiService, LocalStorageService e LocationService
│       ├── widgets/              # DisclaimerBanner, EmergencyCard, UnitCard
│       └── screens/
│           ├── home_screen.dart                 # Tela inicial com atalhos e aviso
│           ├── symptoms_selection_screen.dart   # Seleção de sintomas por categoria
│           ├── guidance_result_screen.dart      # Resultado (UBS vs UPA vs SAMU)
│           ├── units_list_screen.dart           # Lista com busca e filtros de distância
│           ├── unit_detail_screen.dart          # Detalhes, horários, vacinas e rota
│           ├── catalog_screen.dart              # Busca de vacinas e serviços do SUS
│           └── settings_screen.dart             # Nome local e garantias de privacidade
└── README.md
```

---

## 🚀 Como Executar o Projeto

### 1. Pré-requisitos
- [Docker](https://www.docker.com/) e Docker Compose instalados.
- [Node.js 18+](https://nodejs.org/) instalado.
- [Flutter SDK](https://flutter.dev/) instalado e configurado com o Android SDK.

---

### 2. Executando o Backend e Banco de Dados

1. Navegue até a pasta `backend`:
   ```bash
   cd backend
   ```

2. Suba o container PostgreSQL com PostGIS:
   ```bash
   docker-compose up -d postgres
   ```

3. Instale as dependências:
   ```bash
   npm install
   ```

4. Aplique as migrações do Prisma e popule o banco de dados com unidades, serviços e vacinas:
   ```bash
   npm run db:setup
   ```

5. Inicie o servidor em modo de desenvolvimento:
   ```bash
   npm run dev
   ```
   O backend estará ativo em `http://localhost:3000`. Teste o status acessando `http://localhost:3000/health`.

---

### 3. Executando o Aplicativo Mobile (Flutter)

1. Navegue até a pasta `mobile`:
   ```bash
   cd mobile
   ```

2. Obtenha as dependências do Flutter:
   ```bash
   flutter pub get
   ```

3. Execute no emulador Android ou dispositivo conectado:
   ```bash
   flutter run
   ```

> **Dica para Android Emulator:** O aplicativo já vem configurado para acessar a máquina local através de `http://10.0.2.2:3000/api`. Caso vá testar em um dispositivo físico conectado na mesma rede Wi-Fi, abra a tela de **Configurações e Privacidade** do app e informe o IP local do seu computador (ex: `http://192.168.1.100:3000/api`).

---

## 🩺 Matriz de Estratificação e Orientação

O motor de orientação clínica (`GuidanceService`) segue as diretrizes do Ministério da Saúde e do acolhimento com classificação de risco:

1. **🔴 Emergência Máxima (SAMU 192 e Hospital)**:
   - Acionado imediatamente se houver sintomas de alarme (*Red Flags*): dor intensa no peito com aperto, falta de ar severa com dificuldade de falar, sinais de AVC (boca torta/fraqueza súbita), convulsões, sangramentos incontroláveis ou perda de consciência.
   - Orienta a ligar no 192 e não tentar conduzir veículos.

2. **🟠 Urgência (UPA 24 Horas)**:
   - Acionado para sintomas agudos sem risco iminente de morte: febre alta refratária a antitérmicos, ferimentos com necessidade de sutura, suspeitas de fratura, dores abdominais agudas, vômitos persistentes com desidratação ou queimaduras.
   - Apresenta as UPAs mais próximas ordenadas por menor distância com endereço e horário 24h.

3. **🟢 Atenção Básica (UBS / Posto de Saúde)**:
   - Acionado para sintomas leves ou rotineiros: tosse e coriza leves, dor de garganta moderada, renovação de receitas, acompanhamento de pressão alta e diabetes, pré-natal, vacinação e exames de rotina.
   - Apresenta as UBSs de referência do bairro com horário comercial de expediente.

---

## 📱 Principais Telas do Aplicativo

1. **Tela Inicial (`HomeScreen`)**:
   - Saudação personalizada com o nome local ("Olá, [Nome]").
   - Banner permanente de aviso legal e clínico.
   - Botão de emergência de um toque para discar para o **192 (SAMU)** ou **193 (Bombeiros)**.
   - Acesso rápido ao Guia de Sintomas, Unidades Próximas e Vacinas/Serviços.
   - Guia visual resumido sobre a diferença entre UBS, UPA e SAMU.

2. **Seleção de Sintomas (`SymptomsSelectionScreen`)**:
   - Organização por categorias: Emergências, Geral e Febre, Respiratório, Digestivo, Trauma e Dores.
   - Alerta visual específico em vermelho para sinais de gravidade.
   - Seletor de tempo de evolução dos sintomas (< 24h, 1-3 dias, > 1 semana).

3. **Resultado da Orientação (`GuidanceResultScreen`)**:
   - Badge com cor institucional da classificação (Verde: UBS, Laranja: UPA, Vermelho: Emergência).
   - Explicação amigável em linguagem acessível.
   - Aviso obrigatório em destaque de que a orientação é meramente informativa.
   - Checklist de "O que levar" (Documento com foto, Cartão SUS, receitas).
   - Lista das unidades mais próximas aptas para o atendimento com cálculo de distância em km e rota no Google Maps.

4. **Lista e Detalhes de Unidades (`UnitsListScreen` e `UnitDetailScreen`)**:
   - Filtros por tipo de unidade (Todas, UBS, UPA, Hospital).
   - Barra de busca por nome, bairro ou especialidade.
   - Exibição de horário de funcionamento, telefone com discagem direta, serviços prestados e vacinas em estoque.

5. **Catálogo de Vacinas e Serviços (`CatalogScreen`)**:
   - Catálogo de vacinas do calendário SUS (Influenza, Covid, Febre Amarela, Tríplice Viral, etc.) com indicação de quais unidades possuem estoque.
   - Catálogo de procedimentos (Curativos, Odontologia, Raio-X, Exames rápidos).

6. **Privacidade e Configurações (`SettingsScreen`)**:
   - Campo para editar ou apagar o nome informado.
   - Termos de privacidade transparentes explicando que nenhum dado clínico é retido.
   - Opção de limpeza completa de dados locais.
