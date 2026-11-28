# DOKUMEN RENCANA IMPLEMENTASI DATABASE SUPABASE TERINTEGRASI
## Sistem Layanan Peminjaman Kunci Laboratorium & Ruangan Berbasis Web
### Jurusan Teknologi Informasi dan Komputer — Politeknik Negeri Lhokseumawe

---

## 1. Parameter Koneksi & Kredensial Proyek Supabase

| Parameter | Nilai Konfigurasi | Lingkup Penggunaan |
| :--- | :--- | :--- |
| **Project URL** | `https://cxpdmjxmppctqpnesabh.supabase.co` | Endpoint REST API & WebSocket Realtime |
| **Data API Endpoint** | `https://cxpdmjxmppctqpnesabh.supabase.co/rest/v1/` | PostgREST Client Interface |
| **Publishable Key (Anon)** | `sb_publishable_zSa_Df5ssVYErYtxCyRBTw_cZyiMZRx` | Aman disematkan di Frontend Flutter Web (Diproteksi RLS) |
| **Secret Key (Service Role)** | `[REDACTED_SUPABASE_SERVICE_ROLE_KEY]` | **Rahasia**: Khusus Database Migration / Admin Script / Cloud Functions |

> [!CAUTION]
> **Secret Key** tidak boleh di-*hardcode* di dalam kode Flutter Web client yang dapat diakses publik via browser *inspect element*. Secret Key hanya digunakan pada *server-side/migration scripts*. Komunikasi client Flutter Web sepenuhnya menggunakan **Publishable Key** yang diamankan oleh **PostgreSQL Row Level Security (RLS)**.

---

## 2. Arsitektur Database & Alur Keamanan Supabase

```mermaid
flowchart TD
    subgraph FlutterClient ["Frontend Client (Flutter Web)"]
        UI["Clean Light UI + Dynamic Island"]
        ClientAuth["Supabase Auth (JWT)"]
        ClientRealtime["Realtime Channel Listener"]
    end

    subgraph SupabaseCloud ["Supabase Managed Cloud (PostgreSQL 15+)"]
        AuthModule["GoTrue Auth Service (auth.users)"]
        PostgREST["PostgREST API Engine"]
        RLS["Row Level Security (RLS Policies)"]

        subgraph Tables ["Database Tables"]
            Profiles["public.profiles (RBAC & PII Enkripsi)"]
            Rooms["public.rooms_keys (14 Lab & Kunci)"]
            Roster["public.roster_schedules (Jadwal PBM)"]
            Loans["public.loan_requests (State Machine)"]
            MakerChecker["public.maker_checker_logs"]
            AuditTrail["public.tamper_audit_trail (Append-Only Ledger)"]
        end

        subgraph Triggers ["Security Database Triggers"]
            HashTrigger["fn_tamper_evident_audit_trigger() (SHA-256 Chaining)"]
            GuardTrigger["fn_enforce_maker_checker_isolation()"]
        end
    end

    UI -->|HTTPS / TLS 1.3| PostgREST
    PostgREST --> RLS
    RLS --> Tables
    Loans -->|On INSERT/UPDATE| HashTrigger
    MakerChecker -->|On INSERT/UPDATE| HashTrigger
    HashTrigger -->|Append Block| AuditTrail
    Loans -->|Listen Changes| ClientRealtime
```

---

## 3. Skema Basis Data Relasional (DDL SQL Siap Eksekusi)

Struktur DDL lengkap beserta trigger otomatis dan aturan RLS telah kami siapkan di berkas [supabase_schema.sql](file:///d:/flutter1/rivalskripsi/supabase_schema.sql):

1. **`public.profiles`**: Menyimpan profil pengguna, peran (*Peminjam, Maker, Checker, Admin*), program studi, dan data NIM/NIP yang terenkripsi.
2. **`public.rooms_keys`**: Inventaris 14 laboratorium & ruangan JTIK PNL beserta status fisik kunci (*AVAILABLE, IN_USE, RESERVED, MAINTENANCE*).
3. **`public.roster_schedules`**: Jadwal perkuliahan PBM Semester Gasal TA 2026-2027 (TRKJ, TRMM, TRPL, TI) terhubung dengan kode ruangan.
4. **`public.loan_requests`**: Rekaman pengajuan peminjaman kunci lengkap dengan status transisi (*PENDING_MAKER, PENDING_CHECKER, ACTIVE_IN_USE, RETURN_PENDING, COMPLETED, REJECTED*).
5. **`public.maker_checker_logs`**: Log audit bertingkat yang memisahkan otorisasi Petugas 1 (Maker) dan Petugas 2 (Checker).
6. **`public.tamper_audit_trail`**: Buku besar kriptografi anti-manipulasi (*tamper-evident*) berbasis rantai hash SHA-256.

---

## 4. Mesin Kriptografi Otomatis (*Tamper-Evident Ledger Trigger*)

Fungsi database PostgreSQL `fn_append_tamper_evident_log()` secara otomatis mengunci riwayat peminjaman dengan rantai hash **SHA-256**:

$$H_n = \text{SHA256}(H_{n-1} \parallel \text{Action} \parallel \text{Actor} \parallel \text{Payload})$$

- Jika seorang pengguna atau administrator memanipulasi data di tabel `loan_requests` secara ilegal melalui query langsung, rantai hash pada baris berikutnya akan terputus (*broken chain*).
- Tabel `tamper_audit_trail` dilindungi kebijakan RLS khusus: **Dilarang melakukan UPDATE maupun DELETE**, menjadikannya tabel murni *Append-Only*.

---

## 5. Panduan Langkah Eksekusi di Dashboard Supabase

1. Buka browser dan buka dashboard proyek Anda: `https://supabase.com/dashboard/project/cxpdmjxmppctqpnesabh`.
2. Klik menu **SQL Editor** pada navigasi sisi kiri.
3. Klik tombol **New Query**.
4. Salin seluruh isi berkas [supabase_schema.sql](file:///d:/flutter1/rivalskripsi/supabase_schema.sql) dan tempel ke dalam editor.
5. Tekan tombol **Run (Ctrl + Enter)**.
6. Periksa tab **Table Editor**: Seluruh tabel (`profiles`, `rooms_keys`, `roster_schedules`, `loan_requests`, `maker_checker_logs`, `tamper_audit_trail`) akan otomatis terbuat beserta data awal 14 lab JTIK PNL.
