# FinCore - High Performance Banking Engine

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Build Status](https://img.shields.io/badge/build-passing-brightgreen)]()

**FinCore** is an open-source Core Banking System built with Microservices architecture. It focuses on Data Integrity (Double-Entry Ledger), High Concurrency, and Real-time Processing.

## 📂 Documentation

Detailed documentation is available in the `docs/` directory:

* [📝 Functional & Non-Functional Requirements](docs/requirement.md)
* [🏗️ System Architecture](docs/architecture.md)
* [🔌 API Specification](docs/api_spec.md) (Coming Soon)

## 🚀 Quick Start

You can spin up the entire infrastructure (Postgres, Kafka, Redis) with a single command:

```bash
# 1. Clone the repository
git clone [https://github.com/yourname/fincore.git](https://github.com/yourname/fincore.git)

# 2. Start Infrastructure
docker-compose up -d

# 3. Check status
docker ps