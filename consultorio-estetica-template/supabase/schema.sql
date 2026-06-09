-- =============================================================
-- Aesthetic Clinic Management System — Supabase Schema
-- Version: 1.0
-- =============================================================
-- Run this file first, then rls-policies.sql
-- Compatible with Supabase (PostgreSQL 15+)
-- =============================================================

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- =============================================================
-- STAFF & USERS
-- =============================================================

CREATE TABLE IF NOT EXISTS staff (
  id            UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id       UUID REFERENCES auth.users(id) ON DELETE SET NULL,
  name          TEXT NOT NULL,
  role          TEXT NOT NULL CHECK (role IN ('admin', 'doctor', 'reception', 'finance')),
  email         TEXT,
  phone         TEXT,
  commission_type  TEXT CHECK (commission_type IN ('percentage', 'fixed', 'none')) DEFAULT 'none',
  commission_value NUMERIC(10,2) DEFAULT 0,
  is_active     BOOLEAN DEFAULT true,
  created_at    TIMESTAMPTZ DEFAULT now(),
  updated_at    TIMESTAMPTZ DEFAULT now()
);

-- =============================================================
-- PATIENTS
-- =============================================================

CREATE TABLE IF NOT EXISTS patients (
  id            UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name          TEXT NOT NULL,
  email         TEXT,
  phone         TEXT,
  whatsapp      TEXT,
  birthdate     DATE,
  dni           TEXT,                    -- Argentine national ID
  address       TEXT,
  city          TEXT,
  notes         TEXT,
  tags          TEXT[] DEFAULT '{}',     -- e.g. ['vip', 'referral']
  referred_by   UUID REFERENCES patients(id) ON DELETE SET NULL,
  first_visit   DATE,
  last_visit    DATE,
  total_revenue NUMERIC(12,2) DEFAULT 0,
  is_active     BOOLEAN DEFAULT true,
  deleted_at    TIMESTAMPTZ,             -- soft delete
  created_at    TIMESTAMPTZ DEFAULT now(),
  updated_at    TIMESTAMPTZ DEFAULT now()
);

CREATE INDEX idx_patients_name ON patients USING gin(to_tsvector('spanish', name));
CREATE INDEX idx_patients_phone ON patients(phone);
CREATE INDEX idx_patients_whatsapp ON patients(whatsapp);

-- =============================================================
-- TREATMENTS CATALOG
-- =============================================================

CREATE TABLE IF NOT EXISTS treatments (
  id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name            TEXT NOT NULL,
  category        TEXT,
  description     TEXT,
  duration_min    INTEGER,               -- duration in minutes
  price_ars       NUMERIC(12,2),
  price_usd       NUMERIC(10,2),
  cost_ars        NUMERIC(12,2),         -- auto-calculated from consumables
  margin_pct      NUMERIC(5,2),          -- auto-calculated
  requires_consent BOOLEAN DEFAULT true,
  aftercare_notes TEXT,
  is_active       BOOLEAN DEFAULT true,
  created_at      TIMESTAMPTZ DEFAULT now(),
  updated_at      TIMESTAMPTZ DEFAULT now()
);

-- =============================================================
-- APPOINTMENTS
-- =============================================================

CREATE TABLE IF NOT EXISTS appointments (
  id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  patient_id      UUID NOT NULL REFERENCES patients(id) ON DELETE RESTRICT,
  doctor_id       UUID REFERENCES staff(id) ON DELETE SET NULL,
  treatment_id    UUID REFERENCES treatments(id) ON DELETE SET NULL,
  starts_at       TIMESTAMPTZ NOT NULL,
  ends_at         TIMESTAMPTZ NOT NULL,
  status          TEXT DEFAULT 'scheduled' CHECK (
    status IN ('scheduled', 'confirmed', 'in_progress', 'completed', 'cancelled', 'no_show')
  ),
  price_ars       NUMERIC(12,2),
  price_usd       NUMERIC(10,2),
  payment_method  TEXT,                  -- mp_letik, patagonia_debit, bbva_credit, cash_ars, cash_usd
  payment_status  TEXT DEFAULT 'pending' CHECK (payment_status IN ('pending', 'partial', 'paid')),
  deposit_amount  NUMERIC(12,2) DEFAULT 0,
  notes           TEXT,
  gcal_event_id   TEXT,                  -- Google Calendar event ID for sync
  reminder_sent   BOOLEAN DEFAULT false,
  created_at      TIMESTAMPTZ DEFAULT now(),
  updated_at      TIMESTAMPTZ DEFAULT now()
);

CREATE INDEX idx_appointments_patient ON appointments(patient_id);
CREATE INDEX idx_appointments_starts_at ON appointments(starts_at);
CREATE INDEX idx_appointments_status ON appointments(status);

-- =============================================================
-- INVENTORY
-- =============================================================

CREATE TABLE IF NOT EXISTS inventory_items (
  id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name            TEXT NOT NULL,
  brand           TEXT,
  category        TEXT,
  unit            TEXT,                  -- ml, units, g, vials
  cost_per_unit   NUMERIC(10,4),
  currency        TEXT DEFAULT 'ARS' CHECK (currency IN ('ARS', 'USD')),
  stock_current   NUMERIC(10,2) DEFAULT 0,
  stock_minimum   NUMERIC(10,2) DEFAULT 0,  -- reorder point
  stock_maximum   NUMERIC(10,2),
  supplier        TEXT,
  supplier_code   TEXT,
  anmat_registry  TEXT,                  -- ANMAT registration number
  notes           TEXT,
  is_active       BOOLEAN DEFAULT true,
  created_at      TIMESTAMPTZ DEFAULT now(),
  updated_at      TIMESTAMPTZ DEFAULT now()
);

-- Lot tracking for ANMAT compliance
CREATE TABLE IF NOT EXISTS inventory_lots (
  id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  item_id         UUID NOT NULL REFERENCES inventory_items(id) ON DELETE RESTRICT,
  lot_number      TEXT NOT NULL,
  expiry_date     DATE,
  quantity        NUMERIC(10,2) NOT NULL,
  quantity_remaining NUMERIC(10,2) NOT NULL,
  purchase_date   DATE,
  purchase_price  NUMERIC(10,4),
  currency        TEXT DEFAULT 'ARS',
  supplier        TEXT,
  invoice_number  TEXT,
  created_at      TIMESTAMPTZ DEFAULT now()
);

CREATE INDEX idx_lots_item ON inventory_lots(item_id);
CREATE INDEX idx_lots_expiry ON inventory_lots(expiry_date);

-- All stock movements (in/out)
CREATE TABLE IF NOT EXISTS inventory_movements (
  id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  item_id         UUID NOT NULL REFERENCES inventory_items(id) ON DELETE RESTRICT,
  lot_id          UUID REFERENCES inventory_lots(id) ON DELETE SET NULL,
  appointment_id  UUID REFERENCES appointments(id) ON DELETE SET NULL,
  patient_id      UUID REFERENCES patients(id) ON DELETE SET NULL,  -- ANMAT traceability
  movement_type   TEXT NOT NULL CHECK (movement_type IN ('in', 'out', 'adjustment', 'expired', 'returned')),
  quantity        NUMERIC(10,2) NOT NULL,
  unit_cost       NUMERIC(10,4),
  notes           TEXT,
  created_by      UUID REFERENCES staff(id) ON DELETE SET NULL,
  created_at      TIMESTAMPTZ DEFAULT now()
);

CREATE INDEX idx_movements_item ON inventory_movements(item_id);
CREATE INDEX idx_movements_appointment ON inventory_movements(appointment_id);

-- =============================================================
-- FINANCIAL
-- =============================================================

CREATE TABLE IF NOT EXISTS transactions (
  id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  type            TEXT NOT NULL CHECK (type IN ('income', 'expense')),
  category        TEXT,
  description     TEXT,
  amount_ars      NUMERIC(12,2),
  amount_usd      NUMERIC(10,2),
  payment_method  TEXT,
  account         TEXT,                  -- mp_letik, patagonia, bbva, cash_ars, cash_usd
  appointment_id  UUID REFERENCES appointments(id) ON DELETE SET NULL,
  patient_id      UUID REFERENCES patients(id) ON DELETE SET NULL,
  receipt_url     TEXT,
  transaction_date DATE NOT NULL DEFAULT CURRENT_DATE,
  notes           TEXT,
  created_by      UUID REFERENCES staff(id) ON DELETE SET NULL,
  created_at      TIMESTAMPTZ DEFAULT now(),
  updated_at      TIMESTAMPTZ DEFAULT now()
);

CREATE INDEX idx_transactions_date ON transactions(transaction_date);
CREATE INDEX idx_transactions_type ON transactions(type);
CREATE INDEX idx_transactions_account ON transactions(account);

-- Pending deposits (señas)
CREATE TABLE IF NOT EXISTS deposits (
  id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  patient_id      UUID NOT NULL REFERENCES patients(id) ON DELETE RESTRICT,
  appointment_id  UUID REFERENCES appointments(id) ON DELETE SET NULL,
  amount_ars      NUMERIC(12,2) DEFAULT 0,
  amount_usd      NUMERIC(10,2) DEFAULT 0,
  payment_method  TEXT,
  status          TEXT DEFAULT 'pending' CHECK (status IN ('pending', 'applied', 'refunded', 'expired')),
  received_at     TIMESTAMPTZ DEFAULT now(),
  applied_at      TIMESTAMPTZ,
  expires_at      TIMESTAMPTZ,
  notes           TEXT,
  created_at      TIMESTAMPTZ DEFAULT now(),
  updated_at      TIMESTAMPTZ DEFAULT now()
);

-- =============================================================
-- FINANCIAL CONFIGURATION ENGINE
-- =============================================================

CREATE TABLE IF NOT EXISTS financial_config (
  id          UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  key         TEXT UNIQUE NOT NULL,
  value       JSONB NOT NULL,
  description TEXT,
  updated_at  TIMESTAMPTZ DEFAULT now(),
  updated_by  UUID REFERENCES staff(id) ON DELETE SET NULL
);

-- Seed default configuration
INSERT INTO financial_config (key, value, description) VALUES
  ('inflation_rate',  '{"monthly": 3.5, "annual": 50}',                                    'Monthly and annual inflation rate %'),
  ('exchange_rate',   '{"usd_ars": 1250, "updated_at": "2026-01-01"}',                     'USD/ARS exchange rate'),
  ('payment_fees',    '{"mp_letik": 4.5, "patagonia_debit": 1.2, "bbva_credit": 8.0, "cash_ars": 0, "cash_usd": 0}', 'Payment processor fees %'),
  ('fixed_costs',     '{"rent": 0, "staff": 0, "utilities": 0, "insurance": 0, "other": 0}', 'Monthly fixed costs in ARS'),
  ('target_margins',  '{"minimum": 40, "target": 60, "premium": 75}',                      'Target margin % by tier'),
  ('working_hours',   '{"monthly": 160, "daily": 8}',                                      'Working hours per month/day')
ON CONFLICT (key) DO NOTHING;

-- =============================================================
-- CLINICAL RECORDS (append-only, Ley 27.706)
-- =============================================================

CREATE TABLE IF NOT EXISTS clinical_records (
  id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  patient_id      UUID NOT NULL REFERENCES patients(id) ON DELETE RESTRICT,
  appointment_id  UUID REFERENCES appointments(id) ON DELETE SET NULL,
  treatment_id    UUID REFERENCES treatments(id) ON DELETE SET NULL,
  doctor_id       UUID REFERENCES staff(id) ON DELETE SET NULL,
  record_type     TEXT NOT NULL CHECK (record_type IN ('consultation', 'treatment', 'followup', 'note')),
  content         JSONB NOT NULL,        -- structured clinical notes
  content_hash    TEXT NOT NULL,         -- SHA-256 for integrity verification
  version         INTEGER DEFAULT 1,
  previous_id     UUID REFERENCES clinical_records(id) ON DELETE SET NULL,
  created_at      TIMESTAMPTZ DEFAULT now()
  -- NO updated_at — records are immutable by law
);

CREATE INDEX idx_clinical_patient ON clinical_records(patient_id);
CREATE INDEX idx_clinical_appointment ON clinical_records(appointment_id);

-- Prevent any UPDATE or DELETE (enforced at application + policy level)
-- See rls-policies.sql for INSERT-only RLS

-- =============================================================
-- INFORMED CONSENTS
-- =============================================================

CREATE TABLE IF NOT EXISTS consent_templates (
  id          UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name        TEXT NOT NULL,
  treatment_id UUID REFERENCES treatments(id) ON DELETE SET NULL,
  content     TEXT NOT NULL,             -- HTML template
  version     TEXT DEFAULT '1.0',
  is_active   BOOLEAN DEFAULT true,
  created_at  TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE IF NOT EXISTS consents (
  id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  patient_id      UUID NOT NULL REFERENCES patients(id) ON DELETE RESTRICT,
  appointment_id  UUID REFERENCES appointments(id) ON DELETE SET NULL,
  template_id     UUID REFERENCES consent_templates(id) ON DELETE RESTRICT,
  signature_data  JSONB,                 -- biometric data from SignaturePad.js
  signature_hash  TEXT,                  -- SHA-256 of document + signature
  pdf_url         TEXT,                  -- stored in Supabase Storage
  signed_at       TIMESTAMPTZ NOT NULL,
  ip_address      TEXT,
  device_info     TEXT,
  created_at      TIMESTAMPTZ DEFAULT now()
  -- Immutable — never updated or deleted
);

-- =============================================================
-- SALES PIPELINE / QUOTES
-- =============================================================

CREATE TABLE IF NOT EXISTS quotes (
  id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  patient_id      UUID NOT NULL REFERENCES patients(id) ON DELETE RESTRICT,
  created_by      UUID REFERENCES staff(id) ON DELETE SET NULL,
  items           JSONB NOT NULL,        -- [{treatment_id, name, quantity, price_ars, price_usd}]
  total_ars       NUMERIC(12,2),
  total_usd       NUMERIC(10,2),
  status          TEXT DEFAULT 'draft' CHECK (
    status IN ('draft', 'sent', 'accepted', 'in_treatment', 'completed', 'rejected', 'expired')
  ),
  valid_until     DATE,
  notes           TEXT,
  created_at      TIMESTAMPTZ DEFAULT now(),
  updated_at      TIMESTAMPTZ DEFAULT now()
);

-- =============================================================
-- AUDIT LOG (required by Ley 27.706 — retain 10 years)
-- =============================================================

CREATE TABLE IF NOT EXISTS audit_log (
  id          UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id     UUID REFERENCES auth.users(id) ON DELETE SET NULL,
  user_name   TEXT,
  table_name  TEXT NOT NULL,
  record_id   UUID NOT NULL,
  action      TEXT NOT NULL CHECK (action IN ('INSERT', 'UPDATE', 'SOFT_DELETE', 'DELETE')),
  old_values  JSONB,
  new_values  JSONB,
  ip_address  TEXT,
  created_at  TIMESTAMPTZ DEFAULT now()
);

CREATE INDEX idx_audit_table_record ON audit_log(table_name, record_id);
CREATE INDEX idx_audit_user ON audit_log(user_id);
CREATE INDEX idx_audit_created_at ON audit_log(created_at);

-- =============================================================
-- TREATMENT CONSUMABLES (recipe linking treatments to inventory)
-- =============================================================

CREATE TABLE IF NOT EXISTS treatment_consumables (
  id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  treatment_id    UUID NOT NULL REFERENCES treatments(id) ON DELETE CASCADE,
  item_id         UUID NOT NULL REFERENCES inventory_items(id) ON DELETE RESTRICT,
  quantity        NUMERIC(10,4) NOT NULL,
  unit            TEXT,
  notes           TEXT,
  UNIQUE(treatment_id, item_id)
);

-- =============================================================
-- TRIGGERS — auto-update updated_at
-- =============================================================

CREATE OR REPLACE FUNCTION update_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DO $$
DECLARE
  tbl TEXT;
BEGIN
  FOREACH tbl IN ARRAY ARRAY[
    'staff', 'patients', 'treatments', 'appointments',
    'inventory_items', 'transactions', 'deposits', 'quotes'
  ]
  LOOP
    EXECUTE format(
      'CREATE TRIGGER trg_%s_updated_at BEFORE UPDATE ON %s
       FOR EACH ROW EXECUTE FUNCTION update_updated_at()',
      tbl, tbl
    );
  END LOOP;
END;
$$;
