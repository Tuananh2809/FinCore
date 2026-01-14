## System Architecture

The following diagram illustrates the high-level data flow, event-driven interactions, and component boundaries of the FinCore system.

![FinCore System Architecture](./images/architecture.png)

> 🛠️ **Developer Note:** The source code for this diagram is available at [`docs/design/architecture.mermaid`](./design/architecture.mermaid). To modify the diagram, please edit the source file and regenerate the image.


---

## 1. Architectural Patterns & Decisions

The FinCore system is built upon **Event-Driven Architecture (EDA)** principles combined with strict **ACID compliant** transaction processing. Below are the core design decisions:

### ⚡ 1.1. Asynchronous Decoupling (Kafka)
Instead of a direct HTTP call from Gateway to Core (Synchronous), we use **Apache Kafka** as a buffer.
* **Why?** To handle "Traffic Spikes" (e.g., Flash Sales). Even if the Core Banking service is slow or under maintenance, the Gateway can still accept requests, ensuring **100% Availability** for the user.
* **Pattern:** Publisher-Subscriber.

### 🛡️ 1.2. Concurrency Control (Redis Distributed Lock)
Financial systems must prevent **Race Conditions** (e.g., a user spamming the "Transfer" button to spend money twice).
* **Solution:** We implement a **Pessimistic Locking** mechanism using Redis.
* **Key:** `lock:wallet:{userId}`.
* **TTL:** 5 seconds (auto-release to prevent deadlocks).

### ⚖️ 1.3. Double-Entry Ledger
We do not simply update a `balance` column. Every financial movement records two entries in the `postings` table:
* **Debit:** Source Account (Decrease).
* **Credit:** Destination Account (Increase).
* **Invariant:** `Sum(Debit) - Sum(Credit) == 0`.

---

## 2. Component Responsibility

### 🅱️ Module B: Payment Gateway (Edge Service)
* **Tech Stack:** Node.js, NestJS (Non-blocking I/O).
* **Role:**
    * Validates JWT Tokens & Client Input.
    * Checks **Idempotency Keys** to prevent duplicate processing.
    * **Fire-and-Forget:** Pushes messages to Kafka and immediately responds to the client (Pending state), reducing UI latency to < 50ms.

### 🅰️ Module A: Core Banking (Domain Service)
* **Tech Stack:** Java 21, Spring Boot 3.
* **Role:**
    * Consumes messages from Kafka.
    * Executes complex business logic (Limits, Fees, Fraud Check).
    * Performs Atomic Database Transactions (PostgreSQL).

---

## 3. Detailed Execution Flow

Refers to the numbered steps in the diagram above:

1.  **Payment Request:** Client sends a POST request with an `Idempotency-Key` header.
2.  **Validation & Locking:** Gateway checks Redis. If the key exists, return the cached result immediately (Idempotency).
3.  **Ingestion:** Gateway wraps the request into an Avro/JSON event and publishes it to the `PAYMENT_INIT` topic.
4.  **Consumption:** Core Banking Service (Consumer Group) picks up the message.
5.  **ACID Transaction:**
    * `BEGIN TRANSACTION`
    * Verify Balance > Amount.
    * Insert `Transaction` record.
    * Insert 2 `Posting` records (Debit/Credit).
    * Update `Account` balance with Optimistic Locking (`version + 1`).
    * `COMMIT`
6.  **Update Cache:** Core updates the new balance to Redis for fast reading.
7.  **Completion Event:** Core publishes a `PAYMENT_DONE` event to Kafka.
8.  **Notification Routing:** Gateway consumes the completion event.
9.  **Real-time Push:** Gateway looks up the active WebSocket connection for that User ID and pushes the success notification.