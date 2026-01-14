/*
 * ==============================================================================
 * FinCore - High Performance Banking Engine
 * Database Schema Initialization
 * Copyright (c) 2026 Nguyen Tuan Anh. All rights reserved.
 * * SPDX-License-Identifier: MIT
 * ==============================================================================
 */

-- 1. Extension: Enable UUID generation
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- =============================================================================
-- SECTION 1: IDENTITY & ACCESS
-- =============================================================================

CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    username VARCHAR(50) UNIQUE NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    full_name VARCHAR(100),
    status VARCHAR(20) DEFAULT 'ACTIVE', -- ACTIVE, BANNED, LOCKED
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- =============================================================================
-- SECTION 2: CORE LEDGER (Accounting)
-- =============================================================================

-- 2.1 Accounts (Snapshot of Balance)
CREATE TABLE accounts (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    currency VARCHAR(3) DEFAULT 'VND',
    balance DECIMAL(19, 4) DEFAULT 0.0000 NOT NULL,
    version INT DEFAULT 1, -- Optimistic Locking Support
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    
    -- Constraint: Tiền trong ví không bao giờ được âm (Quan trọng!)
    CONSTRAINT balance_non_negative CHECK (balance >= 0)
);

-- Index để tìm ví của user nhanh hơn
CREATE INDEX idx_accounts_user_id ON accounts(user_id);

-- 2.2 Transactions (The Financial Event)
CREATE TABLE transactions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    amount DECIMAL(19, 4) NOT NULL,
    currency VARCHAR(3) DEFAULT 'VND',
    description TEXT,
    status VARCHAR(20) DEFAULT 'PENDING', -- PENDING, COMPLETED, FAILED
    reference_id VARCHAR(100), -- Mã tham chiếu từ hệ thống ngoài hoặc Order ID
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_transactions_created_at ON transactions(created_at);

-- 2.3 Postings (The Immutable Ledger Entries)
CREATE TABLE postings (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    transaction_id UUID NOT NULL REFERENCES transactions(id) ON DELETE CASCADE,
    account_id UUID NOT NULL REFERENCES accounts(id),
    amount DECIMAL(19, 4) NOT NULL, -- Số tiền biến động
    direction VARCHAR(10) NOT NULL, -- 'DEBIT' (Trừ) hoặc 'CREDIT' (Cộng)
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_postings_transaction_id ON postings(transaction_id);
CREATE INDEX idx_postings_account_id ON postings(account_id);

-- =============================================================================
-- SECTION 3: RELIABILITY & SECURITY
-- =============================================================================

-- 3.1 Idempotency Keys (Exactly-Once Processing)
CREATE TABLE idempotency_keys (
    key VARCHAR(255) PRIMARY KEY,
    user_id UUID REFERENCES users(id),
    request_payload JSONB,
    response_payload JSONB,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    locked_at TIMESTAMPTZ
);

-- 3.2 Audit Logs (Security Tracing)
CREATE TABLE audit_logs (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    action VARCHAR(50) NOT NULL,
    entity_name VARCHAR(50) NOT NULL,
    entity_id UUID NOT NULL,
    actor_id UUID,
    old_values JSONB,
    new_values JSONB,
    ip_address VARCHAR(45),
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_audit_logs_entity_id ON audit_logs(entity_id);

-- 3.3 Payment Requests (Gateway / QR Codes)
CREATE TABLE payment_requests (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    order_id VARCHAR(100) UNIQUE NOT NULL,
    amount DECIMAL(19, 4) NOT NULL,
    status VARCHAR(20) DEFAULT 'PENDING',
    qr_code_url TEXT,
    expires_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- End of Script