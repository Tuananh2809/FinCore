# 2. Use Event-Driven Architecture with Kafka

* **Status:** Accepted
* **Date:** 2026-01-14

## Context
The system expects high traffic spikes (e.g., during flash sales).
A traditional synchronous HTTP architecture (Gateway calling Core directly) has issues:
1.  **Blocking:** If Core is slow, Gateway hangs, and the User Experience suffers.
2.  **Cascading Failures:** If Core goes down, the entire system stops accepting requests.

## Decision
We decided to adopt an **Asynchronous Event-Driven Architecture** using **Apache Kafka** as the message broker.
* **Gateway:** Acts as a Producer. It accepts requests, pushes an event to Kafka, and immediately returns "Pending" to the user.
* **Core Banking:** Acts as a Consumer. It processes transactions at its own pace.

## Consequences
### Positive
* **High Availability:** Gateway can accept requests even if Core is down for maintenance.
* **Load Leveling:** Kafka acts as a buffer, protecting the Core database from being overwhelmed by traffic spikes.
* **Decoupling:** Services are loosely coupled.

### Negative
* **Eventual Consistency:** Users do not see their balance update immediately. The UI must handle the "Pending" state and listen for WebSocket updates.
* **Debug Difficulty:** Tracing a request across multiple asynchronous services is harder than a simple HTTP trace.