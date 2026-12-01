<div align="center">

# Dryvo

**Plataforma Full-Stack para Gestão Inteligente de Orçamentos, Obras e Finanças no Setor de Drywall**

[![Java 21](https://img.shields.io/badge/Java-21-ED8B00?style=flat-square&logo=openjdk&logoColor=white)](https://openjdk.org/)
[![Spring Boot](https://img.shields.io/badge/Spring_Boot-4.1.1-6DB33F?style=flat-square&logo=springboot&logoColor=white)](https://spring.io/projects/spring-boot)
[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=flat-square&logo=flutter&logoColor=white)](https://flutter.dev/)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-17-4169E1?style=flat-square&logo=postgresql&logoColor=white)](https://www.postgresql.org/)
[![Flyway](https://img.shields.io/badge/Flyway-Migrations-CC0200?style=flat-square&logo=flyway&logoColor=white)](https://flywaydb.org/)
[![Docker](https://img.shields.io/badge/Docker-Ready-2496ED?style=flat-square&logo=docker&logoColor=white)](https://www.docker.com/)

[LinkedIn](https://www.linkedin.com/in/kauan-gon%C3%A7alves-585370233) • [E-mail](mailto:kauang.costa@gmail.com)

</div>

---

## Visão Geral

O **Dryvo** é uma solução full-stack (API REST + aplicativo mobile Flutter) projetada para profissionais e empresas de **Drywall** gerenciarem todo o ciclo comercial e operacional de suas obras:

- **Cadastro de Clientes & Histórico:** controle de dados de contato, endereço da obra e resumo financeiro por cliente (orçado, aprovado/concluído, pendente e recusado).
- **Catálogo de Materiais:** gestão de insumos com unidades de medida (`UNIT`, `METER`, `SQUARE_METER`, `KG`, `BOX`, `PACK`) e preços padrão.
- **Orçamentos Dinâmicos:** composição com múltiplos itens, mão de obra, custos adicionais, descontos, controle de ciclo de vida (`DRAFT`, `SENT`, `APPROVED`, `REJECTED`, `CANCELLED`, `COMPLETED`) e compartilhamento direto via WhatsApp.
- **Geração de PDF Corporativo:** motor próprio em **Apache PDFBox** que gera orçamentos multi-página com identidade visual Dryvo, tabela zebrada, detalhamento de valores e condições comerciais.
- **Painel Financeiro & Analytics:** acompanhamento mensal de faturamento bruto, custos de materiais e mão de obra, lucro bruto, despesas operacionais e lucro líquido real, com gráfico evolutivo no dashboard.
- **Gestão de Usuários & Troca Segura de Conta:** edição de perfil (`GET /users/me`, `PUT /users/me`) e troca de sessão com reinicialização completa da pilha de navegação e caches locais.

---

## Arquitetura do Sistema

```mermaid
flowchart LR
    App["dryvo-app (Flutter / Dart)"] -->|HTTPS + JWT Bearer| Security["Spring Security (Stateless OAuth2 JWT)"]
    Security --> Controllers["REST Controllers (Auth, Users, Clients, Materials, Quotes, Finance)"]
    Controllers --> Services["Camada de Serviço & Regras de Negócio"]
    Services --> PDF["QuotePdfService (Apache PDFBox 3.0.8)"]
    Services --> JPA["Spring Data JPA / Hibernate"]
    JPA --> DB[("PostgreSQL + Flyway (V1–V10)")]
```

### Estrutura do Monorepo

```text
Dryvo/
├── dryvo-api/                  # Backend Java 21 + Spring Boot 4.1.1
│   ├── src/main/java/.../
│   │   ├── auth/               # Registro, login e emissão JWT
│   │   ├── common/             # BaseEntity, OwnedEntity e GlobalExceptionHandler
│   │   ├── company/            # Perfil da empresa
│   │   ├── config/             # SecurityConfig, JwtConfig, PasswordConfig
│   │   ├── client/             # CRUD de clientes e histórico financeiro
│   │   ├── finance/            # Resumos mensais, histórico e despesas
│   │   ├── health/             # Health check da API e banco
│   │   ├── jwt/                # Geração e assinatura de tokens
│   │   ├── material/           # Catálogo de materiais e unidades
│   │   ├── quote/              # Orçamentos, itens, status e geração de PDF
│   │   └── user/               # Perfil do titular autenticado
│   ├── src/main/resources/
│   │   ├── db/migration/       # 10 migrations versionadas com Flyway (V1..V10)
│   │   ├── application.yml     # Configuração local / dev via variáveis de ambiente
│   │   └── application-prod.yml# Perfil de produção (Render + Supabase)
│   ├── Dockerfile              # Build multi-stage (Maven + Temurin 21 JRE Alpine)
│   └── docker-compose.yml      # PostgreSQL 17 Alpine para desenvolvimento local
├── dryvo-app/                  # Aplicativo Mobile Flutter
│   ├── lib/
│   │   ├── main.dart           # Telas, fluxos de navegação e consumo da API
│   │   └── src/
│   │       ├── core/           # Constantes e Design System (DryvoColors)
│   │       └── models/         # Modelos tipados e serialização JSON
│   └── test/                   # Testes de widget Flutter
└── README.md
```

---

## Destaques de Engenharia

- **Isolamento Multi-Tenant (`OwnedEntity`):** todas as entidades de domínio herdam de `OwnedEntity`, vinculando registros ao `owner_id` do usuário autenticado para garantir isolamento estrito entre contas.
- **Unicidade de E-mail em 3 Camadas:**
  1. *Frontend Flutter:* normalização (`trim().toLowerCase()`) e validação antes do envio.
  2. *Backend Spring Boot:* normalização centralizada (`Locale.ROOT`), exceção `DuplicateEmailException` (`409 Conflict`) e tratamento global de `DataIntegrityViolationException` para proteção contra *race conditions*.
  3. *PostgreSQL:* índice único funcional (`lower(trim(email))`) garantido via migrations Flyway (`V2` e `V10`).
- **Autenticação Stateless com JWT & BCrypt:** `SessionCreationPolicy.STATELESS`, senhas com `BCryptPasswordEncoder` e validação de tokens via `spring-boot-starter-oauth2-resource-server`.
- **Documentação OpenAPI / Swagger:** integrada com `springdoc-openapi-starter-webmvc-ui` em `/swagger-ui.html`.
- **Deploy em Nuvem:** backend containerizado com `Dockerfile` multi-stage, configurado para **Render** e banco **PostgreSQL (Supabase)** via variáveis de ambiente.

---

## Endpoints da API

| Módulo | Método | Rota | Acesso | Descrição |
| :--- | :--- | :--- | :--- | :--- |
| **Health** | `GET` | `/health` | Público | Status da aplicação e conectividade |
| **Auth** | `POST` | `/auth/register` | Público | Cadastro de usuário e empresa |
| **Auth** | `POST` | `/auth/login` | Público | Autenticação e emissão de JWT |
| **Usuários** | `GET` / `PUT` | `/users/me` | JWT | Consulta e edição do perfil autenticado |
| **Clientes** | `GET` / `POST` | `/clients` | JWT | Listagem e cadastro de clientes |
| **Clientes** | `PUT` / `DELETE` | `/clients/{id}` | JWT | Atualização e remoção de cliente |
| **Clientes** | `GET` | `/clients/{id}/history` | JWT | Estatísticas e orçamentos do cliente |
| **Materiais** | `GET` / `POST` | `/materials` | JWT | Listagem e cadastro de materiais |
| **Materiais** | `PUT` / `DELETE` | `/materials/{id}` | JWT | Atualização e remoção de material |
| **Orçamentos** | `GET` / `POST` | `/quotes` | JWT | Listagem e criação de orçamentos |
| **Orçamentos** | `GET` / `PUT` | `/quotes/{id}` | JWT | Detalhes e edição de orçamento |
| **Orçamentos** | `PUT` | `/quotes/{id}/status` | JWT | Transição de status do orçamento |
| **Orçamentos** | `DELETE` | `/quotes/{id}` | JWT | Exclusão de orçamento |
| **Orçamentos** | `GET` | `/quotes/{id}/pdf` | JWT | Download do PDF gerado pela API |
| **Financeiro** | `GET` | `/finance/summary` | JWT | Resumo financeiro mensal (receita, custos, lucro líquido) |
| **Financeiro** | `GET` | `/finance/history` | JWT | Série histórica financeira |
| **Financeiro** | `GET` / `POST` | `/finance/expenses` | JWT | Listagem e lançamento de despesas |
| **Financeiro** | `PUT` / `DELETE` | `/finance/expenses/{id}` | JWT | Edição e exclusão de despesa |

---

## Como Executar Localmente

### Pré-requisitos
- **Java 21+** e **Docker / Docker Compose** (para o backend)
- **Flutter SDK 3.x** (para o aplicativo mobile)

### 1. Backend (`dryvo-api`)

```bash
cd dryvo-api

# 1. Crie seu arquivo .env a partir do exemplo
cp .env.example .env

# 2. Suba o PostgreSQL local com Docker
docker compose up -d

# 3. Execute a API (Linux/macOS: ./mvnw | Windows: .\mvnw.cmd)
./mvnw spring-boot:run
```

A API iniciará na porta configurada (`SERVER_PORT`, padrão `8085` em `dev`) com o Swagger disponível em `http://localhost:8085/swagger-ui.html`.

### 2. Aplicativo Mobile (`dryvo-app`)

```bash
cd dryvo-app
flutter pub get
flutter run
```

> **Nota:** Para apontar o app para a API local em vez do ambiente em nuvem, ajuste `AppConstants.apiUrl` em `dryvo-app/lib/src/core/constants/app_constants.dart`.

---

## Testes e Qualidade

### Backend (`dryvo-api`)
Testes unitários cobrindo autenticação (`AuthServiceTest`), gestão de perfil (`UserServiceTest`), cálculos de orçamento (`QuoteCalculationTest`), geração de PDF (`QuotePdfServiceTest`) e resumo financeiro (`FinanceServiceTest`):

```bash
cd dryvo-api
./mvnw test
```

### Mobile (`dryvo-app`)

```bash
cd dryvo-app
flutter analyze
flutter test
```

---

## Autor

**Kauan Gonçalves Costa**  
Desenvolvedor Java Backend & Full-Stack

[![LinkedIn](https://img.shields.io/badge/LinkedIn-Kauan_Costa-0A66C2?style=flat-square&logo=linkedin)](https://www.linkedin.com/in/kauan-gon%C3%A7alves-585370233)
[![GitHub](https://img.shields.io/badge/GitHub-kauancra08-181717?style=flat-square&logo=github)](https://github.com/kauancra08)
[![E-mail](https://img.shields.io/badge/Email-kauang.costa%40gmail.com-D14836?style=flat-square&logo=gmail&logoColor=white)](mailto:kauang.costa@gmail.com)
