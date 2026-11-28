-- ==============================================================================
-- SKRIP PERBAIKAN & AKTIVASI INTEGRASI SUPABASE (JTIK PNL)
-- Jalankan skrip ini di SQL Editor Supabase Dashboard (icon '>_' di menu kiri):
-- https://supabase.com/dashboard/project/cxpdmjxmppctqpnesabh/sql/new
-- ==============================================================================

-- 1. BERIKAN HAK AKSES DASAR KE ROLE API SUPABASE (ANON, AUTHENTICATED, SERVICE_ROLE)
GRANT USAGE ON SCHEMA public TO anon, authenticated, service_role;
GRANT ALL ON ALL TABLES IN SCHEMA public TO anon, authenticated, service_role;
GRANT ALL ON ALL SEQUENCES IN SCHEMA public TO anon, authenticated, service_role;
GRANT ALL ON ALL ROUTINES IN SCHEMA public TO anon, authenticated, service_role;

ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON TABLES TO anon, authenticated, service_role;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON SEQUENCES TO anon, authenticated, service_role;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON ROUTINES TO anon, authenticated, service_role;

-- 2. PASTIKAN TIPE ENUM SUDAH ADA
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

-- 3. PERBAIKAN KEBIJAKAN ROW LEVEL SECURITY (RLS) TABEL PROFILES
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Public profiles read" ON public.profiles;
CREATE POLICY "Public profiles read" ON public.profiles 
FOR SELECT USING (true);

DROP POLICY IF EXISTS "Allow user and anon insert profile" ON public.profiles;
CREATE POLICY "Allow user and anon insert profile" ON public.profiles 
FOR INSERT WITH CHECK (true);

DROP POLICY IF EXISTS "Users update own profile" ON public.profiles;
CREATE POLICY "Users update own profile" ON public.profiles 
FOR UPDATE USING (auth.uid() = id OR auth.role() = 'service_role');

-- 4. TRIGGER SINKRONISASI OTOMATIS AUTH.USERS -> PUBLIC.PROFILES
-- Setiap kali ada yang mendaftar (signup), fungsi ini otomatis menyalin data ke tabel profiles
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
DECLARE
  v_raw_nim TEXT;
  v_raw_name TEXT;
  v_raw_prodi TEXT;
  v_raw_role user_role;
BEGIN
  v_raw_nim := COALESCE(NEW.raw_user_meta_data->>'nim_nip', split_part(NEW.email, '@', 1));
  v_raw_name := COALESCE(NEW.raw_user_meta_data->>'full_name', 'Mahasiswa JTIK PNL');
  v_raw_prodi := COALESCE(NEW.raw_user_meta_data->>'prodi', 'Teknologi Rekayasa Komputer Jaringan (TRKJ)');
  
  BEGIN
    v_raw_role := (NEW.raw_user_meta_data->>'role')::user_role;
  EXCEPTION WHEN OTHERS THEN
    v_raw_role := 'PEMINJAM'::user_role;
  END;

  INSERT INTO public.profiles (
    id,
    username,
    full_name,
    role,
    prodi,
    encrypted_nim_nip,
    is_active,
    created_at,
    updated_at
  ) VALUES (
    NEW.id,
    v_raw_nim,
    v_raw_name,
    v_raw_role,
    v_raw_prodi,
    v_raw_nim,
    TRUE,
    NOW(),
    NOW()
  )
  ON CONFLICT (id) DO UPDATE SET
    full_name = EXCLUDED.full_name,
    prodi = EXCLUDED.prodi,
    username = EXCLUDED.username,
    encrypted_nim_nip = EXCLUDED.encrypted_nim_nip,
    updated_at = NOW();

  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;

-- Pasang Trigger ke auth.users
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- 5. SINKRONISASI DATA PENGGUNA YANG SUDAH TERLANJUR DAFTAR DI AUTH.USERS (SEPERTI AKUN 'rival')
-- Perintah ini langsung memasukkan user yang sudah ada ke tabel public.profiles!
INSERT INTO public.profiles (
  id,
  username,
  full_name,
  role,
  prodi,
  encrypted_nim_nip,
  is_active
)
SELECT 
  u.id,
  COALESCE(u.raw_user_meta_data->>'nim_nip', split_part(u.email, '@', 1)),
  COALESCE(u.raw_user_meta_data->>'full_name', 'Mahasiswa JTIK'),
  'PEMINJAM'::user_role,
  COALESCE(u.raw_user_meta_data->>'prodi', 'Teknologi Rekayasa Komputer Jaringan (TRKJ)'),
  COALESCE(u.raw_user_meta_data->>'nim_nip', split_part(u.email, '@', 1)),
  TRUE
FROM auth.users u
ON CONFLICT (id) DO UPDATE SET
  full_name = EXCLUDED.full_name,
  prodi = EXCLUDED.prodi,
  username = EXCLUDED.username;

-- ==============================================================================
-- 5B. FUNGSI DAFTAR MURNI NIM/NIP & PASSWORD (TANPA EMAIL / NO SMTP)
-- ==============================================================================
CREATE OR REPLACE FUNCTION public.register_without_email(
  p_nim_nip TEXT,
  p_full_name TEXT,
  p_prodi TEXT,
  p_password TEXT
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER SET search_path = public, auth
AS $$
DECLARE
  v_user_id UUID;
  v_encrypted_pw TEXT;
BEGIN
  -- Cek jika user sudah terdaftar di auth.users
  SELECT id INTO v_user_id FROM auth.users WHERE email = p_nim_nip || '@pnl.ac.id';
  IF v_user_id IS NOT NULL THEN
    RETURN jsonb_build_object('success', true, 'user_id', v_user_id, 'message', 'User already exists');
  END IF;

  v_user_id := gen_random_uuid();
  v_encrypted_pw := crypt(p_password, gen_salt('bf'));

  -- Masukkan ke auth.users langsung di dalam engine PostgreSQL tanpa trigger email
  INSERT INTO auth.users (
    instance_id,
    id,
    aud,
    role,
    email,
    encrypted_password,
    email_confirmed_at,
    raw_app_meta_data,
    raw_user_meta_data,
    created_at,
    updated_at
  ) VALUES (
    '00000000-0000-0000-0000-000000000000',
    v_user_id,
    'authenticated',
    'authenticated',
    p_nim_nip || '@pnl.ac.id',
    v_encrypted_pw,
    NOW(),
    '{"provider": "email", "providers": ["email"]}'::jsonb,
    jsonb_build_object(
      'full_name', p_full_name,
      'nim_nip', p_nim_nip,
      'prodi', p_prodi,
      'role', 'PEMINJAM'
    ),
    NOW(),
    NOW()
  );

  -- Identitas
  INSERT INTO auth.identities (
    id,
    user_id,
    identity_data,
    provider,
    last_sign_in_at,
    created_at,
    updated_at
  ) VALUES (
    v_user_id,
    v_user_id,
    jsonb_build_object('sub', v_user_id::text, 'email', p_nim_nip || '@pnl.ac.id'),
    'email',
    NOW(),
    NOW(),
    NOW()
  ) ON CONFLICT DO NOTHING;

  -- Profil
  INSERT INTO public.profiles (
    id,
    username,
    full_name,
    role,
    prodi,
    encrypted_nim_nip,
    is_active
  ) VALUES (
    v_user_id,
    p_nim_nip,
    p_full_name,
    'PEMINJAM'::user_role,
    p_prodi,
    p_nim_nip,
    TRUE
  ) ON CONFLICT (id) DO UPDATE SET
    full_name = EXCLUDED.full_name,
    prodi = EXCLUDED.prodi,
    username = EXCLUDED.username;

  RETURN jsonb_build_object('success', true, 'user_id', v_user_id);
END;
$$;

GRANT EXECUTE ON FUNCTION public.register_without_email TO anon, authenticated, service_role;

-- 6. PASTIKAN RLS UNTUK TABEL LAIN JUGA BISA DIBACA & DITULIS DENGAN AMAN
DROP POLICY IF EXISTS "Public read rooms" ON public.rooms_keys;
CREATE POLICY "Public read rooms" ON public.rooms_keys FOR SELECT USING (true);

DROP POLICY IF EXISTS "Public read roster" ON public.roster_schedules;
CREATE POLICY "Public read roster" ON public.roster_schedules FOR SELECT USING (true);

DROP POLICY IF EXISTS "Public read loans" ON public.loan_requests;
CREATE POLICY "Public read loans" ON public.loan_requests FOR SELECT USING (true);

DROP POLICY IF EXISTS "Public insert loans" ON public.loan_requests;
CREATE POLICY "Public insert loans" ON public.loan_requests FOR INSERT WITH CHECK (true);

DROP POLICY IF EXISTS "Public update loans" ON public.loan_requests;
CREATE POLICY "Public update loans" ON public.loan_requests FOR UPDATE USING (true);

-- 7. SEED DATA 14 LAB UTAMA JTIK (JIKA BELUM ADA)
INSERT INTO public.rooms_keys (room_code, room_name, building_floor, capacity, status)
VALUES
  ('TIK.101', 'Lab Sistem Operasi & Jaringan Terapan', 'Gedung TIK Lt. 1', '30 Workstation', 'AVAILABLE'),
  ('TIK.102', 'Lab Komputasi Cerdas & Pengolahan Citra', 'Gedung TIK Lt. 1', '32 Workstation', 'AVAILABLE'),
  ('TIK.103', 'Lab Basis Data & Pemrograman', 'Gedung TIK Lt. 1', '32 Workstation', 'AVAILABLE'),
  ('TIK.104', 'Lab Rekayasa Algoritma & Struktur Data', 'Gedung TIK Lt. 1', '30 Workstation', 'AVAILABLE'),
  ('TIK.105', 'Lab Software Engineering & Web Enterprise', 'Gedung TIK Lt. 1', '32 Workstation', 'AVAILABLE'),
  ('TIK.106', 'Lab Pemrograman Berorientasi Objek', 'Gedung TIK Lt. 1', '30 Workstation', 'AVAILABLE'),
  ('TIK.107', 'Lab Praktik Dasar Jaringan Komputer', 'Gedung TIK Lt. 1', '28 Workstation', 'AVAILABLE'),
  ('TIK.201', 'Lab Multimedia Interaktif & Game Dev', 'Gedung TIK Lt. 2', '32 Workstation', 'AVAILABLE'),
  ('TIK.202', 'Lab Grafika Komputer & Animasi 3D', 'Gedung TIK Lt. 2', '30 Workstation', 'AVAILABLE'),
  ('TIK.203', 'Lab Audio Visual & Pasca Produksi', 'Gedung TIK Lt. 2', '24 Workstation', 'AVAILABLE'),
  ('TIK.204', 'Lab Rekayasa Perangkat Lunak & Mobile', 'Gedung TIK Lt. 2', '32 Workstation', 'IN_USE'),
  ('TIK.205', 'Lab Keamanan Jaringan & Cyber Security', 'Gedung TIK Lt. 2', '28 Workstation', 'AVAILABLE'),
  ('TIK.206', 'Lab Cloud Architecture & IoT Embedded', 'Gedung TIK Lt. 2', '30 Workstation', 'AVAILABLE'),
  ('TIK.207', 'Lab Riset Skripsi & Kecerdasan Buatan', 'Gedung TIK Lt. 2', '20 Workstation', 'AVAILABLE')
ON CONFLICT (room_code) DO NOTHING;
