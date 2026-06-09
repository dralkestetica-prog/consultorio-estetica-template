-- =============================================================
-- Row Level Security Policies
-- Run AFTER schema.sql
-- =============================================================
-- Roles: admin, doctor, reception, finance
-- =============================================================

-- Helper function: get current user's role
CREATE OR REPLACE FUNCTION get_user_role()
RETURNS TEXT AS $$
  SELECT role FROM staff WHERE user_id = auth.uid() AND is_active = true LIMIT 1;
$$ LANGUAGE sql SECURITY DEFINER;

-- =============================================================
-- Enable RLS on all tables
-- =============================================================

ALTER TABLE staff               ENABLE ROW LEVEL SECURITY;
ALTER TABLE patients            ENABLE ROW LEVEL SECURITY;
ALTER TABLE treatments          ENABLE ROW LEVEL SECURITY;
ALTER TABLE appointments        ENABLE ROW LEVEL SECURITY;
ALTER TABLE inventory_items     ENABLE ROW LEVEL SECURITY;
ALTER TABLE inventory_lots      ENABLE ROW LEVEL SECURITY;
ALTER TABLE inventory_movements ENABLE ROW LEVEL SECURITY;
ALTER TABLE transactions        ENABLE ROW LEVEL SECURITY;
ALTER TABLE deposits            ENABLE ROW LEVEL SECURITY;
ALTER TABLE financial_config    ENABLE ROW LEVEL SECURITY;
ALTER TABLE clinical_records    ENABLE ROW LEVEL SECURITY;
ALTER TABLE consent_templates   ENABLE ROW LEVEL SECURITY;
ALTER TABLE consents            ENABLE ROW LEVEL SECURITY;
ALTER TABLE quotes              ENABLE ROW LEVEL SECURITY;
ALTER TABLE audit_log           ENABLE ROW LEVEL SECURITY;
ALTER TABLE treatment_consumables ENABLE ROW LEVEL SECURITY;

-- =============================================================
-- PATIENTS — All authenticated staff can read/insert; only admin can delete (soft)
-- =============================================================

CREATE POLICY "patients_read" ON patients
  FOR SELECT USING (auth.role() = 'authenticated');

CREATE POLICY "patients_insert" ON patients
  FOR INSERT WITH CHECK (auth.role() = 'authenticated');

CREATE POLICY "patients_update" ON patients
  FOR UPDATE USING (auth.role() = 'authenticated');

-- Soft delete only (set deleted_at), no hard DELETE except admin
CREATE POLICY "patients_delete" ON patients
  FOR DELETE USING (get_user_role() = 'admin');

-- =============================================================
-- APPOINTMENTS — Reception and admin can manage; doctors can see their own
-- =============================================================

CREATE POLICY "appointments_read" ON appointments
  FOR SELECT USING (
    get_user_role() IN ('admin', 'reception', 'finance')
    OR (get_user_role() = 'doctor' AND doctor_id = (SELECT id FROM staff WHERE user_id = auth.uid()))
  );

CREATE POLICY "appointments_write" ON appointments
  FOR INSERT WITH CHECK (get_user_role() IN ('admin', 'reception'));

CREATE POLICY "appointments_update" ON appointments
  FOR UPDATE USING (get_user_role() IN ('admin', 'reception'));

-- =============================================================
-- TRANSACTIONS — Finance and admin only
-- =============================================================

CREATE POLICY "transactions_read" ON transactions
  FOR SELECT USING (get_user_role() IN ('admin', 'finance'));

CREATE POLICY "transactions_write" ON transactions
  FOR INSERT WITH CHECK (get_user_role() IN ('admin', 'finance', 'reception'));

CREATE POLICY "transactions_update" ON transactions
  FOR UPDATE USING (get_user_role() IN ('admin', 'finance'));

-- =============================================================
-- INVENTORY — All staff read; admin and reception manage
-- =============================================================

CREATE POLICY "inventory_read" ON inventory_items
  FOR SELECT USING (auth.role() = 'authenticated');

CREATE POLICY "inventory_write" ON inventory_items
  FOR INSERT WITH CHECK (get_user_role() IN ('admin', 'reception'));

CREATE POLICY "inventory_update" ON inventory_items
  FOR UPDATE USING (get_user_role() IN ('admin', 'reception'));

CREATE POLICY "lots_read" ON inventory_lots
  FOR SELECT USING (auth.role() = 'authenticated');

CREATE POLICY "lots_write" ON inventory_lots
  FOR INSERT WITH CHECK (get_user_role() IN ('admin', 'reception'));

CREATE POLICY "movements_read" ON inventory_movements
  FOR SELECT USING (auth.role() = 'authenticated');

CREATE POLICY "movements_insert" ON inventory_movements
  FOR INSERT WITH CHECK (auth.role() = 'authenticated');

-- No UPDATE or DELETE on movements (immutable audit trail)

-- =============================================================
-- CLINICAL RECORDS — INSERT only (append-only by law)
-- =============================================================

CREATE POLICY "clinical_read" ON clinical_records
  FOR SELECT USING (get_user_role() IN ('admin', 'doctor'));

CREATE POLICY "clinical_insert" ON clinical_records
  FOR INSERT WITH CHECK (get_user_role() IN ('admin', 'doctor'));

-- No UPDATE or DELETE policies = records are immutable

-- =============================================================
-- FINANCIAL CONFIG — Admin only for write; all authenticated for read
-- =============================================================

CREATE POLICY "config_read" ON financial_config
  FOR SELECT USING (auth.role() = 'authenticated');

CREATE POLICY "config_write" ON financial_config
  FOR ALL USING (get_user_role() = 'admin');

-- =============================================================
-- AUDIT LOG — Read admin only; insert via triggers (service role)
-- =============================================================

CREATE POLICY "audit_read" ON audit_log
  FOR SELECT USING (get_user_role() = 'admin');

-- Inserts to audit_log must use service role key (from n8n/backend)
-- No user-facing INSERT policy

-- =============================================================
-- CONSENTS — Doctor and admin read; insert authenticated
-- =============================================================

CREATE POLICY "consents_read" ON consents
  FOR SELECT USING (get_user_role() IN ('admin', 'doctor'));

CREATE POLICY "consents_insert" ON consents
  FOR INSERT WITH CHECK (auth.role() = 'authenticated');

-- No UPDATE or DELETE (immutable)

-- =============================================================
-- TREATMENTS — All read; admin manages
-- =============================================================

CREATE POLICY "treatments_read" ON treatments
  FOR SELECT USING (auth.role() = 'authenticated');

CREATE POLICY "treatments_write" ON treatments
  FOR ALL USING (get_user_role() = 'admin');

-- =============================================================
-- QUOTES — Reception, admin, finance
-- =============================================================

CREATE POLICY "quotes_read" ON quotes
  FOR SELECT USING (get_user_role() IN ('admin', 'reception', 'finance'));

CREATE POLICY "quotes_write" ON quotes
  FOR INSERT WITH CHECK (get_user_role() IN ('admin', 'reception'));

CREATE POLICY "quotes_update" ON quotes
  FOR UPDATE USING (get_user_role() IN ('admin', 'reception'));

-- =============================================================
-- STAFF — Admin manages; each user sees their own record
-- =============================================================

CREATE POLICY "staff_read_own" ON staff
  FOR SELECT USING (
    user_id = auth.uid() OR get_user_role() = 'admin'
  );

CREATE POLICY "staff_write" ON staff
  FOR ALL USING (get_user_role() = 'admin');
