-- ============================================================
-- V1__init_schema.sql
-- Initial schema for Fintrack Expense Tracker
-- ============================================================

-- ── Extensions ───────────────────────────────────────────────
CREATE EXTENSION IF NOT EXISTS "pgcrypto";  -- gen_random_uuid()

-- ── Users ────────────────────────────────────────────────────
CREATE TABLE users (
    id            UUID         NOT NULL DEFAULT gen_random_uuid(),
    email         VARCHAR(100) NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    first_name    VARCHAR(60)  NOT NULL,
    last_name     VARCHAR(60)  NOT NULL,
    role          VARCHAR(20)  NOT NULL DEFAULT 'USER',
    is_active     BOOLEAN      NOT NULL DEFAULT TRUE,
    created_at    TIMESTAMPTZ  NOT NULL DEFAULT now(),
    updated_at    TIMESTAMPTZ  NOT NULL DEFAULT now(),

    CONSTRAINT pk_users          PRIMARY KEY (id),
    CONSTRAINT uq_users_email    UNIQUE      (email),
    CONSTRAINT ck_users_role     CHECK       (role IN ('USER', 'ADMIN'))
);

-- ── Accounts ─────────────────────────────────────────────────
CREATE TABLE accounts (
    id         UUID           NOT NULL DEFAULT gen_random_uuid(),
    user_id    UUID           NOT NULL,
    name       VARCHAR(100)   NOT NULL,
    type       VARCHAR(20)    NOT NULL,
    balance    NUMERIC(19, 4) NOT NULL DEFAULT 0,
    currency   CHAR(3)        NOT NULL DEFAULT 'USD',
    is_active  BOOLEAN        NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ    NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ    NOT NULL DEFAULT now(),

    CONSTRAINT pk_accounts        PRIMARY KEY (id),
    CONSTRAINT fk_accounts_user   FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE,
    CONSTRAINT ck_accounts_type   CHECK (type IN ('CHECKING', 'SAVINGS', 'CREDIT_CARD', 'CASH', 'INVESTMENT')),
    CONSTRAINT ck_accounts_curr   CHECK (currency ~ '^[A-Z]{3}$')
);

CREATE INDEX idx_accounts_user_id ON accounts (user_id);

-- ── Categories ───────────────────────────────────────────────
CREATE TABLE categories (
    id               UUID        NOT NULL DEFAULT gen_random_uuid(),
    user_id          UUID,                                          -- NULL = system category
    name             VARCHAR(80) NOT NULL,
    transaction_type VARCHAR(10) NOT NULL,
    color            CHAR(7),
    icon             VARCHAR(50),
    is_system        BOOLEAN     NOT NULL DEFAULT FALSE,
    created_at       TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at       TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT pk_categories              PRIMARY KEY (id),
    CONSTRAINT fk_categories_user         FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE,
    CONSTRAINT ck_categories_tx_type      CHECK (transaction_type IN ('DEBIT', 'CREDIT'))
);

CREATE INDEX idx_categories_user_id ON categories (user_id);

-- ── Transactions ─────────────────────────────────────────────
CREATE TABLE transactions (
    id               UUID           NOT NULL DEFAULT gen_random_uuid(),
    account_id       UUID           NOT NULL,
    category_id      UUID,
    amount           NUMERIC(19, 4) NOT NULL,
    type             VARCHAR(10)    NOT NULL,
    description      VARCHAR(255),
    reference        VARCHAR(100),
    transaction_date DATE           NOT NULL,
    created_at       TIMESTAMPTZ    NOT NULL DEFAULT now(),
    updated_at       TIMESTAMPTZ    NOT NULL DEFAULT now(),

    CONSTRAINT pk_transactions             PRIMARY KEY (id),
    CONSTRAINT fk_transactions_account     FOREIGN KEY (account_id)  REFERENCES accounts   (id) ON DELETE CASCADE,
    CONSTRAINT fk_transactions_category    FOREIGN KEY (category_id) REFERENCES categories (id) ON DELETE SET NULL,
    CONSTRAINT ck_transactions_type        CHECK (type IN ('DEBIT', 'CREDIT')),
    CONSTRAINT ck_transactions_amount_pos  CHECK (amount > 0),
    CONSTRAINT uq_transactions_ref         UNIQUE (account_id, reference)  -- prevents duplicate imports
);

CREATE INDEX idx_transactions_account_date ON transactions (account_id, transaction_date DESC);
CREATE INDEX idx_transactions_category     ON transactions (category_id);

-- ── Budgets ───────────────────────────────────────────────────
CREATE TABLE budgets (
    id            UUID           NOT NULL DEFAULT gen_random_uuid(),
    user_id       UUID           NOT NULL,
    category_id   UUID           NOT NULL,
    limit_amount  NUMERIC(19, 4) NOT NULL,
    spent_amount  NUMERIC(19, 4) NOT NULL DEFAULT 0,
    period        VARCHAR(15)    NOT NULL,
    start_date    DATE           NOT NULL,
    end_date      DATE           NOT NULL,
    created_at    TIMESTAMPTZ    NOT NULL DEFAULT now(),
    updated_at    TIMESTAMPTZ    NOT NULL DEFAULT now(),

    CONSTRAINT pk_budgets              PRIMARY KEY (id),
    CONSTRAINT fk_budgets_user         FOREIGN KEY (user_id)     REFERENCES users      (id) ON DELETE CASCADE,
    CONSTRAINT fk_budgets_category     FOREIGN KEY (category_id) REFERENCES categories (id) ON DELETE CASCADE,
    CONSTRAINT ck_budgets_period       CHECK (period IN ('WEEKLY', 'MONTHLY', 'QUARTERLY', 'YEARLY')),
    CONSTRAINT ck_budgets_limit_pos    CHECK (limit_amount > 0),
    CONSTRAINT ck_budgets_dates        CHECK (end_date > start_date)
);

CREATE INDEX idx_budgets_user_id ON budgets (user_id);

-- ── updated_at trigger ────────────────────────────────────────
-- Automatically bumps updated_at on every row update
CREATE OR REPLACE FUNCTION set_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = now();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_users_updated_at        BEFORE UPDATE ON users        FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TRIGGER trg_accounts_updated_at     BEFORE UPDATE ON accounts     FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TRIGGER trg_categories_updated_at   BEFORE UPDATE ON categories   FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TRIGGER trg_transactions_updated_at BEFORE UPDATE ON transactions  FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TRIGGER trg_budgets_updated_at      BEFORE UPDATE ON budgets      FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- ── Seed: System categories ───────────────────────────────────
INSERT INTO categories (name, transaction_type, color, icon, is_system) VALUES
    -- Expense categories
    ('Housing',          'DEBIT',  '#6366F1', 'home',           TRUE),
    ('Groceries',        'DEBIT',  '#10B981', 'shopping-cart',  TRUE),
    ('Transport',        'DEBIT',  '#F59E0B', 'car',            TRUE),
    ('Dining Out',       'DEBIT',  '#EF4444', 'utensils',       TRUE),
    ('Health',           'DEBIT',  '#EC4899', 'heart-pulse',    TRUE),
    ('Entertainment',    'DEBIT',  '#8B5CF6', 'tv',             TRUE),
    ('Utilities',        'DEBIT',  '#14B8A6', 'zap',            TRUE),
    ('Travel',           'DEBIT',  '#F97316', 'plane',          TRUE),
    ('Clothing',         'DEBIT',  '#06B6D4', 'shirt',          TRUE),
    ('Education',        'DEBIT',  '#84CC16', 'book-open',      TRUE),
    ('Personal Care',    'DEBIT',  '#F43F5E', 'sparkles',       TRUE),
    ('Subscriptions',    'DEBIT',  '#A855F7', 'repeat',         TRUE),
    ('Other Expense',    'DEBIT',  '#6B7280', 'circle-dot',     TRUE),
    -- Income categories
    ('Salary',           'CREDIT', '#22C55E', 'briefcase',      TRUE),
    ('Freelance',        'CREDIT', '#3B82F6', 'laptop',         TRUE),
    ('Investments',      'CREDIT', '#EAB308', 'trending-up',    TRUE),
    ('Gifts',            'CREDIT', '#EC4899', 'gift',           TRUE),
    ('Other Income',     'CREDIT', '#6B7280', 'circle-dot',     TRUE);
