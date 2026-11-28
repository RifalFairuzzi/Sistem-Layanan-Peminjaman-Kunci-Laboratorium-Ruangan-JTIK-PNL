-- ==============================================================================
-- SKRIP DATABASE SUPABASE POSTGRESQL LENGKAP
-- SISTEM INFORMASI LAYANAN PEMINJAMAN KUNCI LAB & RUANGAN JTIK PNL
-- Mekanisme: Maker-Checker, Tamper-Evident SHA-256 Ledger, RLS, & Enkripsi
-- Proyek Supabase: https://cxpdmjxmppctqpnesabh.supabase.co
-- ==============================================================================

-- 1. EXTENSIONS
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- 2. ENUM TYPES
DO $$ BEGIN
  CREATE TYPE user_role AS ENUM ('PEMINJAM', 'MAKER', 'CHECKER', 'ADMIN');
EXCEPTION
  WHEN duplicate_object THEN null;
END $$;

DO $$ BEGIN
  CREATE TYPE key_status AS ENUM ('AVAILABLE', 'RESERVED', 'IN_USE', 'MAINTENANCE');
EXCEPTION
  WHEN duplicate_object THEN null;
END $$;

DO $$ BEGIN
  CREATE TYPE loan_status AS ENUM (
    'PENDING_MAKER',
    'PENDING_CHECKER',
    'ACTIVE_IN_USE',
    'RETURN_PENDING_MAKER',
    'RETURN_CHECKER_VERIFIED',
    'COMPLETED',
    'REJECTED',
    'OVERDUE'
  );
EXCEPTION
  WHEN duplicate_object THEN null;
END $$;

-- 3. PROFILES TABLE (Sinkronisasi dengan auth.users)
CREATE TABLE IF NOT EXISTS public.profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  username VARCHAR(50) UNIQUE NOT NULL,
  full_name VARCHAR(120) NOT NULL,
  role user_role NOT NULL DEFAULT 'PEMINJAM',
  prodi VARCHAR(100), -- TRKJ, TRMM, TRPL, TI
  encrypted_nim_nip TEXT,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 4. ROOMS & KEYS INVENTORY (Inventaris Laboratorium & Ruangan JTIK PNL)
CREATE TABLE IF NOT EXISTS public.rooms_keys (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  room_code VARCHAR(30) UNIQUE NOT NULL,
  room_name VARCHAR(120) NOT NULL,
  building_floor VARCHAR(80) NOT NULL,
  capacity VARCHAR(50),
  key_rfid_tag VARCHAR(100),
  status key_status NOT NULL DEFAULT 'AVAILABLE',
  current_borrower_id UUID REFERENCES public.profiles(id),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 5. ROSTER SCHEDULES (Roster Digital PBM Semester Gasal TA 2026-2027)
CREATE TABLE IF NOT EXISTS public.roster_schedules (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  prodi VARCHAR(100) NOT NULL,
  class_name VARCHAR(50) NOT NULL,
  day VARCHAR(20) NOT NULL,
  time_range VARCHAR(50) NOT NULL,
  period_start INT NOT NULL,
  period_end INT NOT NULL,
  subject VARCHAR(150) NOT NULL,
  lecturer VARCHAR(150) NOT NULL,
  room_id UUID REFERENCES public.rooms_keys(id),
  room_code VARCHAR(30) NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 6. LOAN REQUESTS (Maker-Checker State Workflow)
CREATE TABLE IF NOT EXISTS public.loan_requests (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  request_code VARCHAR(40) UNIQUE NOT NULL,
  user_id UUID NOT NULL REFERENCES public.profiles(id),
  room_key_id UUID NOT NULL REFERENCES public.rooms_keys(id),
  purpose TEXT NOT NULL,
  start_time TIMESTAMPTZ NOT NULL,
  expected_return_time TIMESTAMPTZ NOT NULL,
  actual_return_time TIMESTAMPTZ,
  current_status loan_status NOT NULL DEFAULT 'PENDING_MAKER',
  verification_qr_token VARCHAR(120),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 7. MAKER-CHECKER LOGS
CREATE TABLE IF NOT EXISTS public.maker_checker_logs (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  loan_request_id UUID NOT NULL REFERENCES public.loan_requests(id) ON DELETE CASCADE,
  maker_id UUID REFERENCES public.profiles(id),
  maker_action VARCHAR(30),
  maker_notes TEXT,
  maker_timestamp TIMESTAMPTZ,
  checker_id UUID REFERENCES public.profiles(id),
  checker_action VARCHAR(30),
  checker_notes TEXT,
  checker_timestamp TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 8. TAMPER-EVIDENT CRYPTOGRAPHIC AUDIT TRAIL (Append-Only Hash Chain)
CREATE TABLE IF NOT EXISTS public.tamper_audit_trail (
  block_index BIGSERIAL PRIMARY KEY,
  prev_hash VARCHAR(64) NOT NULL,
  current_hash VARCHAR(64) NOT NULL,
  timestamp TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  action_type VARCHAR(60) NOT NULL,
  actor_id UUID REFERENCES public.profiles(id),
  payload_json JSONB NOT NULL,
  signature VARCHAR(128)
);

-- ==============================================================================
-- GENESIS BLOCK INISIALISASI AUDIT TRAIL
-- ==============================================================================
INSERT INTO public.tamper_audit_trail (
  block_index, prev_hash, current_hash, action_type, payload_json
) VALUES (
  0,
  '0000000000000000000000000000000000000000000000000000000000000000',
  encode(digest('GENESIS_BLOCK_JTIK_PNL_KEY_MANAGEMENT_SYSTEM_2026', 'sha256'), 'hex'),
  'GENESIS',
  '{"system": "Sistem Layanan Peminjaman Kunci Lab JTIK PNL", "standard": "Maker-Checker + Tamper-Evident"}'::jsonb
) ON CONFLICT DO NOTHING;

-- ==============================================================================
-- FUNGSI TRIGGER OTOMATIS: TAMPER-EVIDENT HASH CHAIN ENGINE (SHA-256)
-- ==============================================================================
CREATE OR REPLACE FUNCTION public.fn_append_tamper_evident_log()
RETURNS TRIGGER AS $$
DECLARE
  v_last_hash VARCHAR(64);
  v_payload JSONB;
  v_new_hash VARCHAR(64);
  v_actor_id UUID;
  v_action VARCHAR(60);
BEGIN
  SELECT current_hash INTO v_last_hash 
  FROM public.tamper_audit_trail 
  ORDER BY block_index DESC LIMIT 1;
  
  IF v_last_hash IS NULL THEN
    v_last_hash := '0000000000000000000000000000000000000000000000000000000000000000';
  END IF;

  v_actor_id := auth.uid();
  v_action := TG_TABLE_NAME || '_' || TG_OP;
  v_payload := json_build_object(
    'table', TG_TABLE_NAME,
    'operation', TG_OP,
    'new_data', row_to_json(NEW),
    'timestamp', NOW()
  )::jsonb;

  -- H_n = SHA256(H_{n-1} || Action || Actor || Payload)
  v_new_hash := encode(digest(
    v_last_hash || '|' || v_action || '|' || COALESCE(v_actor_id::text, 'SYSTEM') || '|' || v_payload::text,
    'sha256'
  ), 'hex');

  INSERT INTO public.tamper_audit_trail (
    prev_hash,
    current_hash,
    timestamp,
    action_type,
    actor_id,
    payload_json
  ) VALUES (
    v_last_hash,
    v_new_hash,
    NOW(),
    v_action,
    v_actor_id,
    v_payload
  );

  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Pemasangan Trigger Audit
DROP TRIGGER IF EXISTS trg_audit_loan_requests ON public.loan_requests;
CREATE TRIGGER trg_audit_loan_requests
AFTER INSERT OR UPDATE ON public.loan_requests
FOR EACH ROW EXECUTE FUNCTION public.fn_append_tamper_evident_log();

DROP TRIGGER IF EXISTS trg_audit_maker_checker ON public.maker_checker_logs;
CREATE TRIGGER trg_audit_maker_checker
AFTER INSERT OR UPDATE ON public.maker_checker_logs
FOR EACH ROW EXECUTE FUNCTION public.fn_append_tamper_evident_log();

-- ==============================================================================
-- KEBIJAKAN KEAMANAN ROW LEVEL SECURITY (RLS)
-- ==============================================================================
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.rooms_keys ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.roster_schedules ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.loan_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.maker_checker_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.tamper_audit_trail ENABLE ROW LEVEL SECURITY;

-- Profiles Policies
DROP POLICY IF EXISTS "Public profiles read" ON public.profiles;
CREATE POLICY "Public profiles read" ON public.profiles FOR SELECT USING (true);

DROP POLICY IF EXISTS "Users update own profile" ON public.profiles;
CREATE POLICY "Users update own profile" ON public.profiles FOR UPDATE USING (auth.uid() = id);

-- Rooms & Roster Policies
DROP POLICY IF EXISTS "Public read rooms" ON public.rooms_keys;
CREATE POLICY "Public read rooms" ON public.rooms_keys FOR SELECT USING (true);

DROP POLICY IF EXISTS "Public read roster" ON public.roster_schedules;
CREATE POLICY "Public read roster" ON public.roster_schedules FOR SELECT USING (true);

-- Loans Policies
DROP POLICY IF EXISTS "Borrowers read own loans or officers read all" ON public.loan_requests;
CREATE POLICY "Borrowers read own loans or officers read all" ON public.loan_requests FOR SELECT
USING (auth.uid() = user_id OR EXISTS (
  SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role IN ('MAKER', 'CHECKER', 'ADMIN')
));

DROP POLICY IF EXISTS "Borrowers insert loan request" ON public.loan_requests;
CREATE POLICY "Borrowers insert loan request" ON public.loan_requests FOR INSERT
WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "Officers update loan request" ON public.loan_requests;
CREATE POLICY "Officers update loan request" ON public.loan_requests FOR UPDATE
USING (EXISTS (
  SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role IN ('MAKER', 'CHECKER', 'ADMIN')
));

-- Tamper Audit Trail Policies (IMMUTABLE)
DROP POLICY IF EXISTS "Officers read audit trail" ON public.tamper_audit_trail;
CREATE POLICY "Officers read audit trail" ON public.tamper_audit_trail FOR SELECT
USING (EXISTS (
  SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role IN ('MAKER', 'CHECKER', 'ADMIN')
));

DROP POLICY IF EXISTS "No one updates audit trail" ON public.tamper_audit_trail;
CREATE POLICY "No one updates audit trail" ON public.tamper_audit_trail FOR UPDATE USING (false);

DROP POLICY IF EXISTS "No one deletes audit trail" ON public.tamper_audit_trail;
CREATE POLICY "No one deletes audit trail" ON public.tamper_audit_trail FOR DELETE USING (false);

-- ==============================================================================
-- DATA AWAL (SEED DATA): 14 LABORATORIUM UTAMA JTIK PNL
-- ==============================================================================
INSERT INTO public.rooms_keys (room_code, room_name, building_floor, capacity, status)
VALUES
  ('TIK.101', 'Lab Sistem Operasi & Jaringan Terapan', 'Gedung TIK Lt. 1', '30 Workstation', 'AVAILABLE'),
  ('TIK.102', 'Lab Komputasi Cerdas & Pengolahan Citra', 'Gedung TIK Lt. 1', '32 Workstation', 'AVAILABLE'),
  ('TIK.103', 'Lab Basis Data & Pemrograman', 'Gedung TIK Lt. 1', '32 Workstation', 'AVAILABLE'),
  ('TIK.104', 'Lab Rekayasa Algoritma & Struktur Data', 'Gedung TIK Lt. 1', '30 Workstation', 'AVAILABLE'),
  ('TIK.105', 'Lab Software Engineering & Web Enterprise', 'Gedung TIK Lt. 1', '32 Workstation', 'AVAILABLE'),
  ('TIK.106', 'Lab Pemrograman Berorientasi Objek', 'Gedung TIK Lt. 1', '30 Workstation', 'AVAILABLE'),
  ('TIK.107', 'Lab Praktik Dasar Jaringan Komputer', 'Gedung TIK Lt. 1', '28 Workstation', 'AVAILABLE'),
  ('TIK.108', 'Lab Administrasi Server & Cloud', 'Gedung TIK Lt. 1', '28 Workstation + Server Rack', 'AVAILABLE'),
  ('TIK.109', 'Lab Keamanan Siber & Ethical Hacking', 'Gedung TIK Lt. 1', '30 Workstation', 'AVAILABLE'),
  ('TIK.110', 'Lab Layanan Jaringan Virtual & Mikrotik', 'Gedung TIK Lt. 1', '32 Workstation', 'AVAILABLE'),
  ('TIK.111', 'Lab Internet of Things (IoT) & Robotika', 'Gedung TIK Lt. 1', '24 Hardware Bench', 'AVAILABLE'),
  ('TIK.112', 'Lab Sistem Tertanam & Elektronika Digital', 'Gedung TIK Lt. 1', '24 Hardware Bench', 'AVAILABLE'),
  ('TIK.202', 'Lab Multimedia & Sinematografi Digital', 'Gedung TIK Lt. 2', '30 Workstation', 'AVAILABLE'),
  ('TIK.204', 'Lab Rekayasa Perangkat Lunak & Grafika', 'Gedung TIK Lt. 2', '32 Workstation', 'AVAILABLE'),
  ('TDC-308', 'Studio Desain & Animasi Digital', 'Gedung TIK Lt. 3', '28 Workstation High-End', 'AVAILABLE')
ON CONFLICT (room_code) DO NOTHING;
