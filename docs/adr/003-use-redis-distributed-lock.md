# 3. Use Redis for Distributed Locking

* **Status:** Accepted
* **Date:** 2026-01-14

## Context
In a distributed environment with multiple instances of the Core Service, **Race Conditions** are a critical threat.
Example: A user with $100 sends two requests to transfer $100 simultaneously. Without locking, both might check the balance, see $100, and succeed, causing a negative balance or money loss for the bank (Double-Spending).

## Decision
We decided to use **Redis** to implement **Pessimistic Distributed Locking**.
Before processing any transaction for a wallet, the system must acquire a lock key: `lock:wallet:{userId}`.

## Consequences
### Positive
* **Data Safety:** Guarantees that transactions for a single wallet are processed sequentially (Serializability).
* **Performance:** Redis is extremely fast compared to Database Row Locking (`SELECT FOR UPDATE`).

### Negative
* **Single Point of Failure:** If Redis goes down, no transactions can be processed (even if the DB is up).
* **Deadlocks:** We must carefully manage Lock Time-To-Live (TTL) to ensure locks are released if a service crashes.