# 1. Adopt Double-Entry Ledger System

* **Status:** Accepted
* **Date:** 2026-01-14
* **Author:** Nguyen Tuan Anh

## Context
We are building a Core Banking engine where data integrity is paramount.
A common approach in simple apps is to have a single `balance` column in the user table and update it directly (`balance = balance + amount`).
However, this approach has significant risks:
1.  **Lack of Auditability:** It is difficult to trace where the money came from or went to.
2.  **Data Corruption:** In case of system errors, money can be created or destroyed out of thin air.

## Decision
We decided to implement a **Double-Entry Ledger System**.
Every financial transaction must record at least two entries in the `postings` table:
* One **Debit** entry (decrease assets/increase liability).
* One **Credit** entry (increase assets/decrease liability).

The fundamental accounting equation must always hold true: `Sum(Debit) - Sum(Credit) = 0`.

## Consequences
### Positive
* **Traceability:** We can reconstruct the entire history of an account from the beginning of time.
* **Error Detection:** If the sum is not zero, we immediately know there is a bug or data corruption.
* **Professionalism:** Adheres to international accounting standards (GAAP).

### Negative
* **Complexity:** The logic for writing transactions is more complex than simple addition/subtraction.
* **Storage:** Requires storing more rows in the database (at least 2 rows per transaction).