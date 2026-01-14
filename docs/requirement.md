# 📝 FinCore - High Performance Banking Engine

> **Status:** Active Development  
> **Author:** Nguyen Tuan Anh  
> **License:** MIT License  
> **Type:** Microservices / Fintech / Data Engineering   
> **Last Updated:** 2026-01-14

### 🕒 Revision History
| Date | Version | Description | Author |
| :--- | :--- | :--- | :--- |
| 2026-01-14 | 1.0 | Initial Release | Tuan Anh |
| 2026-01-14 | 1.1 | Added MIT License & Completed Roadmap Phase 1 | Tuan Anh |
| 2026-02-15 | 1.1 | Added requirements for "Savings Account" | Tuan Anh |

---

## 📋 Table of Contents
1. [Project Overview](#project-overview)  
2. [System Architecture & Modules](#system-architecture-&-modules)
3. [Functional Requirements](#functional-requirements)
4. [Non-Functional Requirements](#non-functional-requirements)
5. [Database Schema](#database-schema)

---

## 1. Project Overview
**FinCore** is a Core Banking Engine designed to simulate real-world fintech operations. The system serves as a centralized ledger and payment processing hub, enabling users to perform secure deposits, withdrawals, and peer-to-peer transfers with real-time feedback.

**Technical Constraints & Scope** to meet the performance and scalability requirements, the system must adhere to the following technical constraints:
- **Architecture:** Must be built as Microservices to ensure scalability.
- **Core Technology:** The Ledger Service must use Java (for type safety and precision), while the Gateway must use Node.js (for non-blocking I/O).


---

## 2. System Architecture & Modules
The system follows a **Microservices Architecture** pattern, divided into three distinct layers to ensure separation of concerns and independent scalability.


### 🅰️ Module A: Core Banking Service

**Role:** The Domain Service acting as the **Single Source of Truth (SSOT)** for all financial data.

**Technology Stack:** Java 21, Spring Boot 3, PostgreSQL 16, Redis.

**Responsibility:** Manages User Identities, Wallet Lifecycles, and the General Ledger.

**Key Engineering Principles:**
* **Double-Entry Bookkeeping:** Implements strict accounting rules where every transaction consists of balanced Debit and Credit entries ($Assets = Liabilities + Equity$).
* **ACID Compliance:** Leverages Database Transactions to guarantee atomicity and consistency, preventing partial updates during failures.
* **Distributed Concurrency Control:** Utilizes **Redis** for distributed locking to prevent race conditions (double-spending) during high-frequency transactions.

    ---

### 🅱️ Module B: Payment Gateway Service
**Role:** The **Edge Service / API Gateway** responsible for request ingestion and traffic orchestration.

**Technology Stack:** Node.js (NestJS), Apache Kafka, WebSockets.

**Responsibility:** Manages high-throughput payment requests, secure QR code generation, and real-time client communication.

**Key Engineering Principles:**
* **Asynchronous Event-Driven Architecture:** Decouples traffic ingestion from transaction processing by producing events to **Apache Kafka**, ensuring non-blocking I/O and high availability.
* **Secure QR Generation:** Generates dynamic, digitally signed QR codes to ensure transaction authenticity and prevent tampering.
* **Real-time Feedback Loop:** Manages persistent **WebSocket** connections to push instantaneous transaction status updates to clients, eliminating the need for client-side polling.

    ---

### 🅾️ Module C: Client Dashboard & Visualization
**Role:** The **Presentation Layer** serving both end-users and administrators.

**Technology Stack:** Next.js (React), TypeScript, WebSocket Client.

**Responsibility:** Provides a responsive interface for wallet operations and visualizes real-time system analytics.

**Key Engineering Principles:**
* **Mobile-First Design Strategy:** Simulates a native mobile wallet experience through a responsive web interface (PWA), focusing on touch interactions and usability.
* **Real-time Data Binding:** Consumes **WebSocket** events from the Gateway to update account balances and transaction statuses instantly without page reloads.
* **Operational Intelligence Visualization:** Features an Admin Dashboard that aggregates data to display system health metrics and cash flow heatmaps in real-time.

---
## 3. Functional Requirements

### 🅰️ Module A: Core Banking Features
**Goal:** Handles core financial operations and ensures data integrity.

**Deposit Processing:**
* Simulates fund ingress from an External Bank to a User Wallet.
* Implements **Double-Entry Bookkeeping** (Debit: External Bank / Credit: User Wallet).

**P2P Internal Transfer:**
  * Executes money transfers between two internal users.
  * **Constraint:** Sender must have sufficient funds.
  * **Constraint:** Transaction must be atomic (ACID compliant) to prevent partial updates.

    ---

### 🅱️ Module B: Payment Gateway Features
**Goal:** Manages high-throughput ingestion and real-time processing.

**Secure QR Generation:**
  * Generates dynamic QR codes containing transaction metadata (`orderId`, `amount`).
  * **Security:** QR codes are digitally signed to prevent tampering.

**Payment Ingestion & Orchestration:**
  * Accepts payment requests and publishes events to **Apache Kafka** for asynchronous processing, ensuring high availability.

    ---

### 🅾️ Module C: Client & Dashboard Features
**Goal:** Provides user interfaces and real-time visualization.

**Real-time Balance Update:**
  * Instantly updates user wallet balances upon transaction completion via **WebSockets**.

**Transaction History:**
  * Allows users to view their immutable transaction logs (Credit/Debit entries).

**System Audit Log (Admin):**
  * Provides full traceability of funds flow for auditing and reconciliation purposes.


---

## 4. Non-Functional Requirements

### Data Consistency & Integrity
* **Double-Entry Compliance:** The system **must** ensure that for every transaction batch, `Sum(Debit) == Sum(Credit)` absolute zero discrepancy.
* **Idempotency Guarantee:** The system must implement **Idempotency Keys** to ensure that retrying a failed network request does not result in duplicate transactions.
* **Eventual Consistency (Saga Pattern):** In case of distributed failures (e.g., Gateway timeout), the system must automatically trigger **Compensating Transactions** (Rollback) to restore wallet balances to their original state.

  ---

### Concurrency Control & Isolation
* **Race Condition Prevention:** The system must handle high-concurrency scenarios (e.g., user spamming the "Pay" button) without causing double-spending.
* **Distributed Locking Strategy:**
    * Must implement **Redis Distributed Lock** (Key: `lock:wallet:{userId}`) to serialize concurrent requests for the same wallet.
    * **Constraint:** Lock TTL (Time-To-Live) set to 5 seconds to prevent deadlocks.
  
  ---

### Scalability & Performance
* **Low Latency:** API response time for the "Payment Request" endpoint must be **< 200ms** under normal load (p95).
* **Asynchronous Offloading:** Heavy, non-critical tasks (Email Notifications, Analytics) must be offloaded to **Kafka consumers** to keep the main thread non-blocking.
* **Deployment Portability:** The entire infrastructure (Apps, DB, Kafka, Redis) must be containerized and runnable via a single command (`docker-compose up`).

---


## 5. Database Schema Design

The system employs a **Double-Entry Ledger Schema** enhanced with audit trails and idempotency checks to ensure enterprise-grade reliability.

![Database ERD](design/database/fincore_erd.png)
> *View source file at: [docs/design/database/schema.dbml](design/database/schema.dbml)*

### Core Domain
* **`users`**: Stores identity credentials (hashed passwords) and KYC profile metadata.
* **`accounts`**:
    * Acts as a **Snapshot/Cache** of the current balance for performant read operations.
    * Includes a **`version`** column for **Optimistic Locking**.
* **`transactions`**:
    * The immutable parent record of a financial event (Timestamp, Description).
    * Linked to **`idempotency_keys`** to prevent duplicate processing.
* **`postings`**:
    * Detailed ledger entries linked to a Transaction.
    * **Rule:** $\sum Debit = \sum Credit$ for every transaction ID.

### System Reliability & Security
* **`idempotency_keys`**:
    * Stores unique request keys from clients to enforce **Exactly-Once Processing**, preventing double-charges during network retries.
* **`audit_logs`**:
    * Records all administrative actions and sensitive data changes for security compliance and tracing.
* **`payment_requests`**:
    * Manages the lifecycle of QR codes (Pending -> Paid -> Expired) generated by the Gateway Service.

---

## 6. Roadmap

- [x] **Phase 1:** Setup Infrastructure (Docker, Kafka, Postgres).
- [ ] **Phase 2:** Implement Core Banking (Java) with Double-Entry logic.
- [ ] **Phase 3:** Implement Payment Gateway (NestJS) & Kafka Integration.
- [ ] **Phase 4:** Build Frontend (Next.js) & WebSocket Integration.
- [ ] **Phase 5:** Load Testing with JMeter & Documentation.


