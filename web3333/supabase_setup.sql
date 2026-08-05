-- ════════════════════════════════════════════════════════════
--  DENR Talipan – Seed Inventory System
--  Supabase SQL Setup
--  Run this in: Supabase Dashboard → SQL Editor → New Query
-- ════════════════════════════════════════════════════════════


-- ── 1. USERS TABLE ──────────────────────────────────────────
-- Stores admin and personnel profiles linked to Supabase Auth
CREATE TABLE IF NOT EXISTS public.users (
    id                     UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    username               TEXT NOT NULL UNIQUE,
    role                   TEXT NOT NULL DEFAULT 'personnel' CHECK (role IN ('admin', 'personnel')),
    display_name           TEXT,
    email                  TEXT,
    department             TEXT,
    phone                  TEXT,
    must_change_password   BOOLEAN NOT NULL DEFAULT true,
    created_by             TEXT,
    created_at             TIMESTAMPTZ DEFAULT NOW()
);

-- If you already ran this file before on an existing project, run this
-- separately to add the new columns without losing your data:
-- ALTER TABLE public.users ADD COLUMN IF NOT EXISTS must_change_password BOOLEAN NOT NULL DEFAULT true;
-- ALTER TABLE public.users ADD COLUMN IF NOT EXISTS created_by TEXT;

-- ── 2. SEEDS TABLE ──────────────────────────────────────────
-- Core seed inventory managed by Admin
CREATE TABLE IF NOT EXISTS public.seeds (
    id           BIGSERIAL PRIMARY KEY,
    name         TEXT NOT NULL,
    stock        INTEGER NOT NULL DEFAULT 0,
    requested    INTEGER NOT NULL DEFAULT 0,
    description  TEXT,
    image        TEXT,          -- stored as base64 data URL
    added_by     TEXT,
    created_at   TIMESTAMPTZ DEFAULT NOW(),
    updated_at   TIMESTAMPTZ DEFAULT NOW()
);

-- ── 3. REQUESTS TABLE ───────────────────────────────────────
-- Seed requests submitted by Personnel
CREATE TABLE IF NOT EXISTS public.requests (
    id            BIGSERIAL PRIMARY KEY,
    username      TEXT NOT NULL,
    seed_name     TEXT NOT NULL,
    seed_id       BIGINT REFERENCES public.seeds(id) ON DELETE SET NULL,
    quantity      INTEGER NOT NULL DEFAULT 1,
    notes         TEXT,
    status        TEXT NOT NULL DEFAULT 'Pending' CHECK (status IN ('Pending', 'Approved', 'Rejected')),
    admin_notes   TEXT,
    reviewed_by   TEXT,
    reviewed_at   TIMESTAMPTZ,
    date_str      TEXT,
    created_at    TIMESTAMPTZ DEFAULT NOW()
);

-- ── 4. LOGIN TRAIL TABLE ────────────────────────────────────
-- Records every successful login
CREATE TABLE IF NOT EXISTS public.login_trail (
    id         BIGSERIAL PRIMARY KEY,
    username   TEXT NOT NULL,
    role       TEXT,
    login_at   TIMESTAMPTZ DEFAULT NOW()
);

-- ── 5. AUDIT LOGS TABLE ─────────────────────────────────────
-- Records every admin action
CREATE TABLE IF NOT EXISTS public.audit_logs (
    id         BIGSERIAL PRIMARY KEY,
    action     TEXT NOT NULL,
    details    TEXT,
    username   TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW()
);


-- ════════════════════════════════════════════════════════════
--  ROW LEVEL SECURITY (RLS) POLICIES
--  Enable RLS then set policies so only authenticated users
--  can access their own data
-- ════════════════════════════════════════════════════════════

-- Enable RLS on all tables
ALTER TABLE public.users       ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.seeds       ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.requests    ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.login_trail ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.audit_logs  ENABLE ROW LEVEL SECURITY;


-- ── HELPER: is_admin() ───────────────────────────────────────
-- SECURITY DEFINER lets this function bypass RLS internally so
-- checking "am I an admin?" doesn't recurse into the policies
-- below. Only ever returns a boolean — never exposes row data.
CREATE OR REPLACE FUNCTION public.is_admin()
RETURNS BOOLEAN
LANGUAGE sql
SECURITY DEFINER
STABLE
SET search_path = public
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.users WHERE id = auth.uid() AND role = 'admin'
  );
$$;

-- ── USERS policies ──────────────────────────────────────────
-- Everyone can read/update their own profile row. Admins can also
-- read, create, and update EVERY row — this is what powers the
-- Admin → Accounts screen (listing accounts, creating new admin /
-- personnel accounts, forcing a password reset).
DROP POLICY IF EXISTS "users_select_own" ON public.users;
DROP POLICY IF EXISTS "users_insert_own" ON public.users;
DROP POLICY IF EXISTS "users_update_own" ON public.users;

CREATE POLICY "users_select_own_or_admin"
  ON public.users FOR SELECT
  USING (auth.uid() = id OR public.is_admin());

CREATE POLICY "users_insert_own_or_admin"
  ON public.users FOR INSERT
  WITH CHECK (auth.uid() = id OR public.is_admin());

CREATE POLICY "users_update_own_or_admin"
  ON public.users FOR UPDATE
  USING (auth.uid() = id OR public.is_admin());


-- ── SEEDS policies ──────────────────────────────────────────
-- All authenticated users can read seeds
CREATE POLICY "seeds_select_authenticated"
  ON public.seeds FOR SELECT
  USING (auth.role() = 'authenticated');

-- All authenticated users can insert/update/delete seeds
-- (role enforcement happens in the app JS — admin only triggers these)
CREATE POLICY "seeds_insert_authenticated"
  ON public.seeds FOR INSERT
  WITH CHECK (auth.role() = 'authenticated');

CREATE POLICY "seeds_update_authenticated"
  ON public.seeds FOR UPDATE
  USING (auth.role() = 'authenticated');

CREATE POLICY "seeds_delete_authenticated"
  ON public.seeds FOR DELETE
  USING (auth.role() = 'authenticated');


-- ── REQUESTS policies ────────────────────────────────────────
-- All authenticated users can read all requests (admin needs all, personnel filtered in JS)
CREATE POLICY "requests_select_authenticated"
  ON public.requests FOR SELECT
  USING (auth.role() = 'authenticated');

-- Any authenticated user can submit a request
CREATE POLICY "requests_insert_authenticated"
  ON public.requests FOR INSERT
  WITH CHECK (auth.role() = 'authenticated');

-- Any authenticated user can update (admin approves/rejects)
CREATE POLICY "requests_update_authenticated"
  ON public.requests FOR UPDATE
  USING (auth.role() = 'authenticated');


-- ── LOGIN TRAIL policies ─────────────────────────────────────
CREATE POLICY "trail_select_authenticated"
  ON public.login_trail FOR SELECT
  USING (auth.role() = 'authenticated');

CREATE POLICY "trail_insert_authenticated"
  ON public.login_trail FOR INSERT
  WITH CHECK (auth.role() = 'authenticated');

CREATE POLICY "trail_delete_authenticated"
  ON public.login_trail FOR DELETE
  USING (auth.role() = 'authenticated');


-- ── AUDIT LOG policies ───────────────────────────────────────
CREATE POLICY "audit_select_authenticated"
  ON public.audit_logs FOR SELECT
  USING (auth.role() = 'authenticated');

CREATE POLICY "audit_insert_authenticated"
  ON public.audit_logs FOR INSERT
  WITH CHECK (auth.role() = 'authenticated');


-- ════════════════════════════════════════════════════════════
--  SEED SAMPLE DATA  (optional — delete if not needed)
-- ════════════════════════════════════════════════════════════
INSERT INTO public.seeds (name, stock, requested, description, added_by)
VALUES
  ('Narra',     800,  42, 'National tree of the Philippines. Hardwood species.', 'admin1'),
  ('Mahogany',  1200, 56, 'Fast-growing timber species used in reforestation.', 'admin1'),
  ('Molave',    320,  18, 'Endemic hardwood, highly durable.', 'admin1'),
  ('Ipil',      45,   12, 'Rare timber species. Limited stock.', 'admin1'),
  ('Almaciga',  0,    8,  'Resin-producing tree. Currently out of stock.', 'admin1'),
  ('Kamagong',  90,   24, 'Also known as Philippine ebony. Dense hardwood.', 'admin1'),
  ('Tindalo',   210,  31, 'Endemic Philippine hardwood with reddish color.', 'admin1');


-- ════════════════════════════════════════════════════════════
--  BOOTSTRAP ADMIN ACCOUNT (one-time, manual)
--
--  There is no self-registration in this system — every account
--  (admin or personnel) is created by an existing admin, from
--  inside the app (Admin → Accounts → Create Account). But the
--  very FIRST admin has to be created by hand, once, here:
--
--  1. Supabase Dashboard → Authentication → Users → Add User
--       Email: admin1@denrtalipan.sis   Password: (choose a strong one)
--  2. Copy that user's UUID, then run the INSERT below with it.
--  3. must_change_password defaults to TRUE, so this bootstrap
--     admin will be required to set a new password the first
--     time they sign in. From then on, use Admin → Accounts to
--     create every other admin/personnel account — no more manual
--     SQL needed.
-- ════════════════════════════════════════════════════════════

-- UNCOMMENT AND REPLACE THE UUID AFTER CREATING THE AUTH USER:
-- INSERT INTO public.users (id, username, role, display_name, created_by)
-- VALUES
--   ('REPLACE_WITH_ADMIN1_UUID', 'admin1', 'admin', 'Administrator 1', 'bootstrap');


-- ════════════════════════════════════════════════════════════
--  REALTIME  — Enable realtime for live updates
-- ════════════════════════════════════════════════════════════
-- Run these to enable Supabase Realtime on the key tables:
ALTER PUBLICATION supabase_realtime ADD TABLE public.seeds;
ALTER PUBLICATION supabase_realtime ADD TABLE public.requests;
