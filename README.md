<div align="center">

# 🏦 BankIt

### A production-grade, event-driven digital banking platform

*Secure money transfers, real-time fraud detection, payment requests, and audit-grade traceability — built on Spring Boot, Oracle, Kafka & Redis.*

<br/>

![Java](https://img.shields.io/badge/Java-26-orange?style=for-the-badge&logo=openjdk&logoColor=white)
![Spring Boot](https://img.shields.io/badge/Spring_Boot-3.5.14-6DB33F?style=for-the-badge&logo=springboot&logoColor=white)
![Oracle](https://img.shields.io/badge/Oracle_XE-F80000?style=for-the-badge&logo=oracle&logoColor=white)
![Apache Kafka](https://img.shields.io/badge/Apache_Kafka-231F20?style=for-the-badge&logo=apachekafka&logoColor=white)
![Redis](https://img.shields.io/badge/Redis-DC382D?style=for-the-badge&logo=redis&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-2496ED?style=for-the-badge&logo=docker&logoColor=white)

![JWT](https://img.shields.io/badge/Auth-JWT-000000?style=flat-square&logo=jsonwebtokens)
![Spring Security](https://img.shields.io/badge/Spring_Security-6DB33F?style=flat-square&logo=springsecurity&logoColor=white)
![OutSystems](https://img.shields.io/badge/Frontend-OutSystems-D6482C?style=flat-square)
![Swagger](https://img.shields.io/badge/API_Docs-OpenAPI_3-85EA2D?style=flat-square&logo=swagger&logoColor=black)
![WebSocket](https://img.shields.io/badge/Realtime-STOMP_WebSocket-010101?style=flat-square&logo=socketdotio&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-blue?style=flat-square)

</div>

---

## 📖 Overview

**BankIt** is a full-stack digital banking backend that models the core of a real retail bank: users hold bank accounts, move money to one another, add beneficiaries, request payments, and receive real-time notifications — all while every sensitive action is audited and every transaction is silently screened for fraud.

The system solves several problems that matter in real financial software:

| Problem | How BankIt solves it |
| :--- | :--- |
| **Money movement must be atomic and safe** | Transfers run inside a single `@Transactional` unit that validates, debits, credits, and records the transaction together. |
| **Fraud must be caught without slowing users down** | Fraud analysis runs **asynchronously** via Kafka *after* the transaction commits, so the user gets an instant response while a separate consumer screens the transaction against four rules. |
| **Reads must stay fast under load** | Redis caches balances, dashboard analytics, and user details, with targeted cache eviction on every transfer. |
| **Every action must be traceable** | A dedicated audit log records logins, transfers, password changes, registrations and more. |
| **Sessions must be revocable** | JWTs are stateless, but logout blacklists the token in Redis until it naturally expires. |

The **frontend is built in OutSystems** (`frontend/BankIt.oml`) and communicates with the Spring Boot backend purely over REST + WebSocket.

> ⚠️ **Note on scope:** This README is generated strictly from the source code in the repository. Where a detail (e.g. exact frontend screen behavior inside the compiled `.oml`) cannot be determined from source, it is called out explicitly rather than guessed.

---

## ✨ Features

- 🔐 **JWT Authentication** — stateless login with HMAC-SHA256 signed tokens (24h expiry)
- 👥 **Role-Based Access Control** — `CUSTOMER` and `ADMIN` roles enforced via method-level security
- 🏦 **Automatic Account Provisioning** — every new user gets an active INR bank account on registration
- 💸 **Money Transfer** — atomic, validated peer-to-peer transfers by phone number or email
- 📨 **Payment Requests** — request money from other users; approve / reject workflow
- 👨‍👩‍👦 **Beneficiary Management** — add, search, view and remove saved payees
- 🚨 **Fraud Detection** — asynchronous rule engine (high-value, rapid transfers, account draining, unusual amounts)
- 🔔 **Real-Time Notifications** — Kafka-driven notifications delivered live over STOMP WebSockets
- 📊 **Dashboard Analytics** — total balance, transaction count, money sent/received, beneficiary count
- 🧾 **PDF Account Statements** — date-ranged statements rendered from HTML to PDF
- 📝 **Audit Logging** — full trail of security- and money-sensitive actions (admin-only access)
- 🔑 **OTP Password Reset** — email-based OTP with Redis-backed expiry & cooldown
- 🚪 **Token Blacklisting** — logout invalidates JWTs via Redis until expiry
- ⚡ **Redis Caching** — cached balances, analytics & user details with smart eviction
- 📚 **OpenAPI / Swagger UI** — self-documenting REST API
- 🩺 **Spring Boot Actuator** — health & metrics endpoints
- 🐳 **Dockerized** — one-command spin-up of the entire stack (app + Oracle + Kafka + Redis + Zookeeper)

---

## 🛠️ Tech Stack

| Layer | Technology |
| :--- | :--- |
| **Backend** | Java 26 · Spring Boot 3.5.14 · Spring Web · Spring Data JPA (Hibernate) |
| **Frontend** | OutSystems (`BankIt.oml`) |
| **Database** | Oracle Database XE (`ojdbc11`, Oracle dialect) |
| **Messaging** | Apache Kafka (Confluent 7.4.4) + Zookeeper |
| **Caching / In-Memory** | Redis (Spring Data Redis + Spring Session) |
| **Authentication** | Spring Security · JWT (`jjwt` 0.11.5, HS256) |
| **Realtime** | Spring WebSocket · STOMP · SockJS |
| **Email** | Spring Boot Starter Mail (Gmail SMTP) |
| **PDF / Templating** | OpenHTMLtoPDF · Thymeleaf · jsoup |
| **API Docs** | SpringDoc OpenAPI 3 (Swagger UI) |
| **Monitoring** | Spring Boot Actuator |
| **Containerization** | Docker (multi-stage) · Docker Compose |
| **Build & Tooling** | Maven (wrapper included) · Lombok |

---

## 🏗️ Architecture

BankIt follows a **layered, event-driven architecture**. The synchronous request path is kept lean — validation, balance movement and persistence — while everything that can happen *after* a transaction (fraud screening, notifications) is offloaded to Kafka consumers.

```
OutSystems Frontend
        │  (REST / WebSocket)
        ▼
   REST Controllers        ──►  Swagger / OpenAPI
        │
        ▼
   Service Layer  ◄────────►  Redis (cache: balance, analytics, user details)
        │
        ▼
   JPA Repositories
        │
        ▼
   Oracle Database
        │
        │  on transfer commit → publish event
        ▼
   Kafka (transaction-events)
        ├──►  Fraud Detection Consumer  ──►  FRAUD_ALERT table
        └──►  Notification Consumer      ──►  NOTIFICATION table + WebSocket push
```

**Where Redis fits:** Redis is a first-class citizen — it caches expensive reads (balance, dashboard analytics, user details), stores OTPs and reset sessions with TTLs, and holds blacklisted JWTs after logout.

**Where Kafka fits:** After a money transfer commits, the `PaymentService` publishes a `TransactionCompletedEvent` to the `transaction-events` topic. Two independent consumer groups react to it — one runs fraud detection, the other creates and pushes notifications — fully decoupled from the transfer request.

### System Diagram

```mermaid
flowchart TD
    subgraph Client
        FE["🖥️ OutSystems Frontend<br/>(BankIt.oml)"]
    end

    subgraph Backend["☕ Spring Boot Backend"]
        SEC["🔐 JWT Filter + Spring Security"]
        CTRL["🎯 REST Controllers"]
        SVC["⚙️ Service Layer"]
        REPO["🗄️ JPA Repositories"]
        PROD["📤 Transaction Event Producer"]
        WS["🔔 WebSocket (STOMP)"]
    end

    subgraph Infra["Infrastructure"]
        DB[("🛢️ Oracle DB")]
        REDIS[("⚡ Redis<br/>cache · JWT blacklist · OTP")]
        KAFKA{{"📨 Kafka<br/>transaction-events"}}
    end

    subgraph Consumers["Kafka Consumers"]
        FRAUD["🚨 Fraud Detection<br/>(fraud-detection-group)"]
        NOTIF["🔔 Notification<br/>(notification-group)"]
    end

    FE -->|REST + Bearer JWT| SEC --> CTRL --> SVC
    SVC <--> REPO --> DB
    SVC <-->|cache| REDIS
    SEC <-->|blacklist check| REDIS
    SVC -->|on transfer| PROD --> KAFKA
    KAFKA --> FRAUD --> DB
    KAFKA --> NOTIF --> DB
    NOTIF --> WS -->|live push| FE
```

---

## 📂 Project Structure

The codebase is organized by **feature / bounded context** (each domain owns its controller, service, repository, entity and DTOs), plus shared `common` and `config` modules.

```
BankIt/
├── docker-compose.yml            # App + Oracle + Kafka + Zookeeper + Redis
├── Dockerfile                    # Multi-stage build (Maven → JRE Alpine)
├── pom.xml                       # Maven dependencies
├── frontend/
│   └── BankIt.oml                # OutSystems frontend application
└── src/main/
    ├── resources/
    │   ├── application.yaml       # Central configuration (env-driven)
    │   └── templates/            # Thymeleaf templates (PDF statement)
    └── java/com/project/BankIt_backend/
        ├── auth/                 # Login, register, OTP, logout, JWT tokens
        ├── security/             # JWT service, filter, Spring Security config
        ├── user/                 # User & Role entities, user management
        ├── account/             # Bank accounts, balance, account creation
        ├── transaction/          # Transaction entity & history
        ├── payment/             # Money transfer + payment requests
        ├── beneficiary/          # Saved payees management
        ├── notification/         # In-app + WebSocket notifications
        ├── fraud_detection/      # Rule-based fraud engine & alerts
        ├── audit/                # Audit logging (admin-visible trail)
        ├── dashboard/            # Aggregated analytics
        ├── statement/            # PDF statement generation
        ├── email/                # SMTP email (OTP, attachments)
        ├── kafka_/               # Producer, consumers, topics, events
        │   ├── producer/
        │   ├── consumer/
        │   ├── config/
        │   └── event/
        ├── config/               # Redis, WebSocket configuration
        └── common/
            ├── enums/            # AuditAction, FraudRule, NotificationType, ...
            └── exception/        # Domain exceptions + global handler
```

<details>
<summary><b>📦 Package responsibilities</b></summary>

| Package | Responsibility |
| :--- | :--- |
| `auth` | Registration, login, JWT issuance, logout (token blacklisting), OTP flow, password reset |
| `security` | `JwtService` (sign/verify), `JwtAuthenticationFilter`, `SpringSecurity` filter chain, `ApplicationConfig` |
| `user` | `User` (implements `UserDetails`) & `Role` entities, admin user operations |
| `account` | Account entity, auto-provisioning, balance retrieval (cached) |
| `transaction` | Transaction entity, paginated history, single-transaction lookup |
| `payment` | `PaymentService` — the atomic transfer engine + payment-request lifecycle |
| `beneficiary` | Add / search / list / remove beneficiaries |
| `notification` | Notification persistence, unread counts, WebSocket delivery |
| `fraud_detection` | `FraudDetectionService` — four fraud rules + `FraudAlert` persistence |
| `audit` | `AuditLogService` + admin-only query endpoints |
| `dashboard` | Cached aggregation of balance, counts, money in/out |
| `statement` | Date-ranged PDF statement generation |
| `email` | Gmail SMTP integration (OTP + attachments) |
| `kafka_` | Event producer, fraud & notification consumers, topic config, event DTO |
| `config` | `RedisConfig` (cache manager + TTLs), `WebSocketConfig`, `WebSocketSecurityConfig` |
| `common` | Shared enums and centralized exception handling |

</details>

---

## 🗄️ Database

BankIt uses **Oracle** with Hibernate `ddl-auto: update`, so tables are created/updated automatically from the JPA entities. The following core tables were discovered in the entity classes:

| Table | Purpose | Key Relationships |
| :--- | :--- | :--- |
| `USERS` | Registered users (implements Spring `UserDetails`) | ↔ `ROLES` (many-to-many via `USER_ROLES`) |
| `ROLES` | System roles (`CUSTOMER`, `ADMIN`) | ↔ `USERS` |
| `USER_ROLES` | Join table linking users to roles | `USERS` ↔ `ROLES` |
| `ACCOUNTS` | Bank accounts (balance, currency, status) | → `USERS` (many-to-one) |
| `TRANSACTION` | Completed money transfers | → `ACCOUNTS` (sender & receiver) |
| `BENEFICIARY` | Saved payees | → `USERS`, → `ACCOUNTS` |
| `PAYMENT_REQUESTS` | Money requests between users | → `USERS` (requester & requestedFrom) |
| `NOTIFICATION` | In-app notifications | → `USERS` (sender & receiver) |
| `AUDIT_LOG` | Security/money action trail | → `USERS` |
| `FRAUD_ALERT` | Fraud alerts raised by the engine | → `TRANSACTION` |
| `TOKEN` | Issued JWTs with revoked/expired flags | → `USERS` |

### Entity-Relationship Diagram

```mermaid
erDiagram
    USERS ||--o{ ACCOUNTS : owns
    USERS }o--o{ ROLES : "USER_ROLES"
    USERS ||--o{ TOKEN : holds
    USERS ||--o{ BENEFICIARY : saves
    USERS ||--o{ AUDIT_LOG : generates
    ACCOUNTS ||--o{ TRANSACTION : "sends / receives"
    ACCOUNTS ||--o{ BENEFICIARY : "referenced as payee"
    USERS ||--o{ PAYMENT_REQUESTS : "requester / requestedFrom"
    USERS ||--o{ NOTIFICATION : "sender / receiver"
    TRANSACTION ||--o{ FRAUD_ALERT : "screened by"

    USERS {
        Long userId PK
        String fullName
        String username UK
        String email UK
        String phoneNumber UK
        String password
        String status
        datetime createdAt
    }
    ACCOUNTS {
        Long accountId PK
        Long userId FK
        String accountNo
        Decimal balance
        String currency
        String status
    }
    TRANSACTION {
        Long transactionId PK
        Long senderAccountId FK
        Long receiverAccountId FK
        Decimal amount
        String transactionType
        String status
        String referenceNumber
        datetime transactionDate
    }
    PAYMENT_REQUESTS {
        Long requestId PK
        Long requesterId FK
        Long requestedFromId FK
        Decimal amount
        String status
        datetime createdAt
    }
    FRAUD_ALERT {
        Long alertId PK
        Long transactionId FK
        String ruleTriggered
        String severity
        String status
    }
```

---

## 🔐 Authentication Flow

BankIt uses **stateless JWT authentication**. Sessions are `STATELESS`; every protected request must carry `Authorization: Bearer <token>`. A custom `JwtAuthenticationFilter` runs before Spring's `UsernamePasswordAuthenticationFilter`.

**Step by step:**

1. User logs in with username/email + password (`POST /api/auth/login`).
2. `AuthenticationManager` validates credentials; the account's `ACTIVE` status is checked.
3. `JwtService` generates an **HS256-signed** token with the username as subject and a **24-hour** expiry. Previous valid tokens for the user are revoked and the new one persisted to `TOKEN`.
4. On every subsequent request, `JwtAuthenticationFilter` extracts the token, resolves the username, loads the `UserDetails`, and validates:
   - the signature & expiry are valid, **and**
   - the token is **not blacklisted in Redis**.
5. If valid, an authenticated context is set for the request.
6. On logout, the token is added to Redis as `BLACKLISTED` with a TTL equal to its remaining lifetime — so it can never be reused even though it hasn't expired yet.

```mermaid
sequenceDiagram
    participant U as 🖥️ Frontend
    participant F as 🔐 JwtAuthFilter
    participant A as AuthenticationService
    participant DB as 🛢️ Oracle
    participant R as ⚡ Redis

    U->>A: POST /api/auth/login (credentials)
    A->>DB: validate user & ACTIVE status
    A->>A: generate HS256 JWT (24h)
    A->>DB: revoke old tokens, save new token
    A-->>U: 200 { token }

    Note over U,F: Subsequent protected request
    U->>F: GET /api/... (Bearer token)
    F->>F: verify signature & expiry
    F->>DB: load UserDetails
    F->>R: token blacklisted?
    alt valid & not blacklisted
        F-->>U: ✅ request proceeds
    else invalid / blacklisted
        F-->>U: 403 Forbidden
    end

    Note over U,R: Logout
    U->>R: blacklist token (TTL = remaining life)
```

---

## 💸 Money Transfer Flow

The transfer is the heart of BankIt. `PaymentService.performTransfer()` runs inside a single `@Transactional` boundary. Everything that isn't essential to *completing* the transfer (fraud checks, notifications) is deferred to Kafka.

**What happens on a transfer:**

1. **Resolve parties** — current user is the sender; recipient resolved by phone/email.
2. **Validation** — sender account exists & is `ACTIVE`; amount > 0; sufficient balance; receiver exists & is `ACTIVE`; sender ≠ receiver.
3. **Balance movement** — debit sender, credit receiver, persist both accounts.
4. **Transaction record** — a `TRANSACTION` row is created with a reference number.
5. **Audit log** — a `MONEY_TRANSFERRED` entry is written.
6. **Kafka event** — a `TransactionCompletedEvent` is published to `transaction-events`.
7. **Cache eviction** — `balance` and `data_analytics` caches are evicted for **both** users.
8. **Response** — the transaction details are returned to the caller immediately.

Downstream, **asynchronously**: the fraud consumer screens the transaction, and the notification consumer creates + pushes a notification.

```mermaid
flowchart TD
    Start([POST /api/payment/transfer]) --> Resolve[Resolve sender & receiver]
    Resolve --> V{Validation}
    V -->|Sender inactive| E1[/AccountInactiveException/]
    V -->|Amount ≤ 0| E2[/InvalidTransferAmountException/]
    V -->|Insufficient funds| E3[/InsufficientBalanceException/]
    V -->|Self-transfer| E4[/RequestingYourselfException/]
    V -->|✅ Valid| Debit[Debit sender · Credit receiver]
    Debit --> Save[(Save accounts + TRANSACTION)]
    Save --> Audit[Write MONEY_TRANSFERRED audit log]
    Audit --> Publish[[Publish TransactionCompletedEvent → Kafka]]
    Publish --> Evict[Evict balance & analytics caches]
    Evict --> Resp([Return TransactionResponseDTO])

    Publish -.async.-> Fraud[🚨 Fraud Detection Consumer]
    Publish -.async.-> Notif[🔔 Notification Consumer]
    Fraud -.-> FA[(FRAUD_ALERT)]
    Notif -.-> N[(NOTIFICATION + WebSocket push)]
```

---

## 📨 Kafka

Kafka decouples the **write path** from **side effects**, so fraud screening and notifications never block or slow down a money transfer.

| Aspect | Detail |
| :--- | :--- |
| **Topic** | `transaction-events` (3 partitions, 1 replica) |
| **Event** | `TransactionCompletedEvent` — transactionId, senderId, receiverId, title, message, notificationType |
| **Producer** | `TransactionEventProducer` — publishes after a transfer commits, keyed by transaction ID |
| **Serialization** | JSON (`JsonSerializer` / `JsonDeserializer`) |
| **Consumer offset** | `earliest` |

### Consumers

| Consumer | Group ID | Responsibility |
| :--- | :--- | :--- |
| `FraudDetectionConsumer` | `fraud-detection-group` | Loads the transaction and runs it through the fraud engine |
| `NotificationConsumer` | `notification-group` | Creates an in-app notification and pushes it live over WebSocket |

Because each consumer is in its **own group**, both receive every event independently — fraud analysis and notification delivery run in parallel and are fully isolated from one another.

### 🚨 How Fraud Detection Works

When the fraud consumer receives an event, `FraudDetectionService.analyze()` runs the transaction against **four rules**. Any triggered rule creates a `FRAUD_ALERT` (status `OPEN`) with a severity:

| Rule | Trigger condition | Severity |
| :--- | :--- | :--- |
| **High Value Transaction** | Amount > ₹50,000 | 🔴 HIGH |
| **Rapid Transfers** | ≥ 5 transfers from the account within 10 minutes | 🔴 HIGH |
| **Account Draining** | ≥ 90% of balance transferred **and** ≤ ₹30,000 left | 🔴 HIGH |
| **Unusual Amount** | Amount > 3× the average of the last 10 transfers (needs ≥ 5 prior) | 🟠 MEDIUM |

---

## ⚡ Redis

Redis serves **four distinct roles** in BankIt:

| Use Case | Detail |
| :--- | :--- |
| **Application caching** | Balances, dashboard analytics and user details cached via `@Cacheable` |
| **JWT blacklist** | On logout, the token is stored as `BLACKLISTED` with a TTL equal to its remaining lifetime; the auth filter rejects any blacklisted token |
| **OTP storage** | Password-reset OTPs stored with a 5-minute TTL, plus a 30-second resend cooldown key |
| **Reset sessions** | After OTP verification, a `reset-session` key (5-min TTL) authorizes the actual password change |

### Cache configuration & TTLs

Defined in `RedisConfig` using a `RedisCacheManager` with JSON serialization:

| Cache | TTL | Populated by |
| :--- | :--- | :--- |
| `balance` | 20 minutes | `AccountService.getBalance()` |
| `data_analytics` | 20 minutes | `DashboardService.getDashboard()` |
| `user_details` | 30 minutes | `AuthenticationService.loadUserByUsername()` |
| *(default)* | 1 hour | any other cache |

**Cache eviction:** On every money transfer, `PaymentService` explicitly evicts the `balance` and `data_analytics` caches for **both** sender and receiver, guaranteeing users never see stale balances or analytics after a transaction.

---

## 🐳 Docker

BankIt ships as a fully containerized stack. A **multi-stage Dockerfile** keeps the runtime image small:

- **Stage 1 (build):** `maven:3.9.16-eclipse-temurin-26` — caches dependencies, then builds the JAR (`-DskipTests`).
- **Stage 2 (runtime):** `eclipse-temurin:26-jre-alpine` — runs only the packaged JAR, exposing port `8080`.

### `docker-compose` services

| Container | Image | Port(s) | Role |
| :--- | :--- | :--- | :--- |
| `bankit-app` | *built from Dockerfile* | `8080` | Spring Boot application |
| `oracle-db-1` | `gvenzl/oracle-xe` | `1521` | Oracle database (with healthcheck) |
| `redis-1` | `redis:latest` | `6379` | Cache / blacklist / OTP store |
| `zookeeper-1` | `confluentinc/cp-zookeeper:7.4.4` | `2181` | Kafka coordination |
| `kafka-1` | `confluentinc/cp-kafka:7.4.4` | `9092` | Event streaming |

**How services communicate:** All containers share Compose's default network and address each other by **service name** (e.g. the app connects to `oracle-db-1:1521`, `kafka-1:29092`, `redis-1:6379`). Kafka advertises two listeners — `PLAINTEXT` (`29092`) for in-network containers and `PLAINTEXT_HOST` (`9092`) for host access.

**Startup ordering:** `bankit-app` uses `depends_on` with `condition: service_healthy` on Oracle (waiting for the DB healthcheck to pass) and `service_started` on Kafka and Redis, so the app only boots once its dependencies are ready.

> **Volumes:** The current `docker-compose.yml` does not declare named volumes — database state lives inside the Oracle container's writable layer. Adding a persistent volume for Oracle is listed under [Future Improvements](#-future-improvements).

---

## 📡 API Endpoints

> Base URL: `http://localhost:8080`
> 🔓 = public · 🔒 = requires JWT · 👑 = requires `ADMIN` role

<details open>
<summary><b>🔐 Authentication — <code>/api/auth</code></b></summary>

| Method | Endpoint | Description | Auth |
| :--- | :--- | :--- | :---: |
| `POST` | `/register-user` | Register a new customer (auto-creates a bank account) | 🔓 |
| `POST` | `/register-admin` | Register a new admin user | 👑 |
| `POST` | `/login` | Authenticate and receive a JWT | 🔓 |
| `POST` | `/logout` | Blacklist the current JWT | 🔓* |
| `PUT` | `/change-password` | Change password (while logged in) | 🔒 |
| `GET` | `/me` | Get the current user's full name | 🔒 |
| `POST` | `/send-otp` | Send a password-reset OTP by email | 🔓 |
| `POST` | `/verify-otp` | Verify the OTP | 🔓 |
| `PUT` | `/forgot-password/reset` | Reset password after OTP verification | 🔓 |

<sub>*Logout is handled by a Spring Security logout handler at `/api/auth/logout`.</sub>
</details>

<details>
<summary><b>💰 Accounts — <code>/api/account</code></b></summary>

| Method | Endpoint | Description | Auth |
| :--- | :--- | :--- | :---: |
| `GET` | `/{userId}` | List accounts for a user | 🔓 |
| `GET` | `/balance` | Total balance of the current user (cached) | 🔒 |
</details>

<details>
<summary><b>💸 Payments — <code>/api/payment</code></b></summary>

| Method | Endpoint | Description | Auth |
| :--- | :--- | :--- | :---: |
| `POST` | `/transfer` | Transfer money to another user | 🔒 |
| `POST` | `/send-request` | Request money from another user | 🔒 |
| `GET` | `/load-incoming-req` | List incoming (pending) payment requests | 🔒 |
| `POST` | `/approve-request/{requestId}` | Approve & pay a payment request | 🔒 |
| `POST` | `/reject-request/{requestId}` | Reject a payment request | 🔒 |
| `GET` | `/outgoing-request-lists` | List the current user's outgoing requests | 🔒 |
| `GET` | `/stats-count` | Approved / pending / rejected request counts | 🔒 |
</details>

<details>
<summary><b>🔁 Transactions — <code>/api/transactions</code></b></summary>

| Method | Endpoint | Description | Auth |
| :--- | :--- | :--- | :---: |
| `GET` | `/my-transactions?page=&size=` | Paginated transaction history | 🔒 |
| `GET` | `/{transactionId}` | Get a single transaction | 🔒 |
</details>

<details>
<summary><b>👥 Beneficiaries — <code>/api/beneficiary</code></b></summary>

| Method | Endpoint | Description | Auth |
| :--- | :--- | :--- | :---: |
| `POST` | `/add` | Add a beneficiary | 🔒 |
| `GET` | `/` | List my beneficiaries | 🔒 |
| `GET` | `/{beneficiaryId}` | Get a beneficiary | 🔒 |
| `GET` | `/search/{accountNumber}` | Find a user by account number | 🔒 |
| `DELETE` | `/{beneficiaryId}` | Remove a beneficiary | 🔒 |
</details>

<details>
<summary><b>🔔 Notifications — <code>/api/notification</code></b></summary>

| Method | Endpoint | Description | Auth |
| :--- | :--- | :--- | :---: |
| `GET` | `/all-notifications` | List all notifications | 🔒 |
| `GET` | `/notification-count` | Unread notification count | 🔒 |
| `PATCH` | `/{notificationId}/read` | Mark one as read | 🔒 |
| `PATCH` | `/read-all` | Mark all as read | 🔒 |
</details>

<details>
<summary><b>📊 Dashboard, Statements & Users</b></summary>

| Method | Endpoint | Description | Auth |
| :--- | :--- | :--- | :---: |
| `GET` | `/api/dashboard` | Aggregated analytics for the current user | 🔒 |
| `GET` | `/api/statement/pdf?startDate=&endDate=` | Download a PDF account statement | 🔒 |
| `GET` | `/api/users/all` | List all users | 👑 |
| `DELETE` | `/api/users/{userId}` | Soft-delete a user | 👑 |
</details>

<details>
<summary><b>📝 Audit Logs — <code>/api/audit-logs</code> (Admin only)</b></summary>

| Method | Endpoint | Description | Auth |
| :--- | :--- | :--- | :---: |
| `GET` | `/` | All audit logs | 👑 |
| `GET` | `/recent` | Recent audit logs | 👑 |
| `GET` | `/user/{userId}` | Logs for a user | 👑 |
| `GET` | `/action/{action}` | Logs by action type | 👑 |
| `GET` | `/user/{userId}/action/{action}` | Logs by user + action | 👑 |
| `GET` | `/between?start=&end=` | Logs within a date range | 👑 |
</details>

<details>
<summary><b>✉️ Email — <code>/api/mail</code></b></summary>

| Method | Endpoint | Description | Auth |
| :--- | :--- | :--- | :---: |
| `POST` | `/sendMail` | Send a simple email | 🔓 |
| `POST` | `/sendMailWithAttachment` | Send an email with an attachment | 🔓 |
</details>

> 📚 Full interactive documentation is available at **`/swagger-ui/index.html`** when the app is running.

---

## 🖼️ Screenshots

> Screenshots are placeholders — replace the bracketed markers with real captures from the OutSystems frontend and infrastructure dashboards.

### Login Screen
`[SCREEN - Login Screen]`

### Dashboard
`[SCREEN - Dashboard]`

### Send Money
`[SCREEN - Send Money]`

### Beneficiaries
`[SCREEN - Beneficiary Screen]`

### Payment Requests
`[SCREEN - Payment Request Screen]`

### Notifications
`[SCREEN - Notification Screen]`

### Fraud Detection
`[SCREEN - Fraud Detection Screen]`

### Docker Containers
`[SCREEN - Docker Desktop Containers]`

### Oracle Database
`[SCREEN - Oracle Tables]`

### Kafka
`[SCREEN - Kafka UI]`

---

## ⚙️ Installation

### Prerequisites

- **Docker** & **Docker Compose** (recommended path — brings up everything)
- *Or*, for local (non-Docker) runs: **JDK 26**, **Maven**, and locally running **Oracle XE**, **Redis**, **Kafka + Zookeeper**
- An **OutSystems** environment to open/publish `frontend/BankIt.oml`

### 1. Clone the repository

```bash
git clone https://github.com/ashab003/Bankit.git
cd Bankit
```

### 2. Configure environment variables

The app reads secrets from environment variables (see [Environment Variables](#-environment-variables)). At minimum you need `JWT_SECRET`, `MAIL_PASSWORD`, and the `DB_*` values. When using Docker Compose these are already wired in `docker-compose.yml`.

> 🔒 **Security note:** The repository currently contains sample credentials in `docker-compose.yml` and `application.yaml`. **Rotate these and inject real secrets via environment variables** before any non-local use.

### 3. Run the full stack (recommended)

```bash
docker compose up --build
```

This builds the app image and starts Oracle, Redis, Kafka, Zookeeper and BankIt. The app waits for the Oracle healthcheck before booting.

### 4. Run the backend locally (alternative)

```bash
./mvnw clean package -DskipTests
JWT_SECRET=<base64-secret> MAIL_PASSWORD=<app-password> ./mvnw spring-boot:run
```

### 5. Frontend

Open `frontend/BankIt.oml` in **OutSystems Service Studio** and publish it, pointing its REST integrations at `http://<backend-host>:8080`.

> The `.oml` is a compiled OutSystems artifact; exact screen wiring must be inspected inside Service Studio and cannot be determined from this repository's source alone.

### 6. Access the app

| Service | URL |
| :--- | :--- |
| REST API | `http://localhost:8080` |
| Swagger UI | `http://localhost:8080/swagger-ui/index.html` |
| Actuator health | `http://localhost:8080/actuator/health` |

---

## 🔑 Environment Variables

| Variable | Description |
| :--- | :--- |
| `JWT_SECRET` | Base64-encoded HMAC secret used to sign & verify JWTs **(required)** |
| `MAIL_PASSWORD` | SMTP (Gmail app) password for sending OTP / emails **(required)** |
| `DB_HOST` | Oracle host (default: `localhost`) |
| `DB_PORT` | Oracle port (default: `1521`) |
| `DB_NAME` | Oracle service/PDB name (default: `FREEPDB1`; Compose uses `XEPDB1`) |
| `DB_USER` | Oracle username (default: `BANKAPP`) |
| `DB_PASSWORD` | Oracle password |
| `REDIS_HOST` | Redis host (default: `localhost`) |
| `KAFKA_HOST` | Kafka bootstrap host (default: `localhost`) |
| `KAFKA_PORT` | Kafka bootstrap port (default: `9092`; Compose uses `29092` in-network) |

---

## 🚀 Running with Docker

```bash
# Build images and start the entire stack in the foreground
docker compose up --build

# Start in the background
docker compose up --build -d

# Tail the application logs
docker compose logs -f bankit-app

# Stop everything
docker compose down
```

Once healthy:

- **API** → `http://localhost:8080`
- **Swagger UI** → `http://localhost:8080/swagger-ui/index.html`
- **Oracle** → `localhost:1521` · **Redis** → `localhost:6379` · **Kafka** → `localhost:9092`

The `bankit-app` container will hold until Oracle passes its healthcheck, so the first boot may take a little longer while the database initializes.

---

## 🔮 Future Improvements

- 🗃️ **Persistent Oracle volume** — add a named Docker volume so DB state survives container recreation
- 🔐 **Externalized secrets** — move credentials out of `docker-compose.yml` into a secrets manager / `.env`
- 🧪 **Comprehensive test suite** — unit + integration tests (Testcontainers for Oracle/Kafka/Redis)
- 🤖 **ML-based fraud detection** — augment the rule engine with anomaly-detection models
- 📈 **Analytics dashboard** — richer admin-side fraud & transaction analytics
- 🔄 **Kafka KRaft mode** — drop Zookeeper in favor of KRaft
- 📱 **Native mobile app** — complement the OutSystems web frontend
- 🚦 **Rate limiting** — protect auth and transfer endpoints
- ⚙️ **CI/CD pipeline** — automated build, test and image publishing
- ☸️ **Kubernetes deployment** — Helm charts for scalable orchestration
- 📡 **Monitoring & tracing** — Prometheus, Grafana and distributed tracing on top of Actuator

---

## 🤝 Contributing

Contributions are welcome! To contribute:

1. **Fork** the repository
2. Create a feature branch — `git checkout -b feature/amazing-feature`
3. **Commit** your changes — `git commit -m "feat: add amazing feature"`
4. **Push** the branch — `git push origin feature/amazing-feature`
5. Open a **Pull Request** describing your change

Please keep the feature-based package structure, follow the existing coding conventions, and add tests where practical.

---

## 📄 License

This project is released under the **MIT License**.

```
MIT License

Copyright (c) 2026 BankIt

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

---

<div align="center">

**Built with ☕ Spring Boot · 🛢️ Oracle · 📨 Kafka · ⚡ Redis · 🐳 Docker**

⭐ *If you find this project useful, consider giving it a star!*

</div>
