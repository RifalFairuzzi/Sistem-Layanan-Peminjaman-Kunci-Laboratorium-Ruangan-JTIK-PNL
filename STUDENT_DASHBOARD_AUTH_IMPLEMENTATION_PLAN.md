# DOKUMEN RENCANA IMPLEMENTASI (IMPLEMENTATION PLAN)
## Autentikasi Supabase Terintegrasi & Dashboard Mahasiswa
### Sistem Layanan Peminjaman Kunci Lab & Ruangan Berbasis Web — JTIK PNL

---

## 1. Pendahuluan & Gambaran Umum Sistem

Dokumen ini memuat arsitektur teknis dan prosedur implementasi untuk fitur pendaftaran akun baru, autentikasi login terintegrasi **Supabase Cloud**, serta antarmuka **Dashboard Pengguna Mahasiswa (Peminjam)** pada Sistem Layanan Peminjaman Kunci Laboratorium dan Ruangan di Jurusan Teknologi Informasi dan Komputer (JTIK), Politeknik Negeri Lhokseumawe (PNL).

| Komponen | Spesifikasi Teknis |
| :--- | :--- |
| **Backend & Database** | Supabase Cloud (Managed PostgreSQL 15+ & GoTrue Auth) |
| **Project Endpoint** | `https://cxpdmjxmppctqpnesabh.supabase.co` |
| **Protokol Keamanan** | TLS 1.3 HTTPS, JWT Session, Row Level Security (RLS) |
| **Mekanisme Verifikasi** | Verifikasi 2 Petugas (*Maker-Checker Four-Eyes Rule*) |
| **Pencatatan Audit** | *Tamper-Evident SHA-256 Cryptographic Hash Chain Ledger* |
| **Desain Antarmuka** | *Clean Modern Light Theme* (PNL Blue `#1E3A8A`, Slate 50), *Dynamic Island Floating Pill* |

---

## 2. Alur Integrasi Pendaftaran & Login (Supabase GoTrue)

```mermaid
sequenceDiagram
    autonumber
    actor M as Mahasiswa (Peminjam)
    participant UI as Flutter Web UI
    participant SVC as SupabaseService
    participant Auth as Supabase GoTrue (auth.users)
    participant DB as PostgreSQL (public.profiles)
    participant Ledger as Tamper-Evident Ledger

    Note over M,Ledger: ALUR 1: PENDAFTARAN AKUN BARU
    M->>UI: Isi Form Registrasi (Nama, NIM, Prodi, Password)
    UI->>SVC: register(fullName, nimNip, prodi, password)
    SVC->>Auth: POST /auth/v1/signup (email: nim@pnl.ac.id, password)
    Auth-->>SVC: 201 Created (User ID, JWT Access Token)
    SVC->>DB: POST /rest/v1/profiles (id, username, full_name, prodi, role: 'PEMINJAM')
    DB-->>SVC: 201 Inserted
    SVC-->>UI: Registrasi Berhasil & Session Terbentuk
    UI->>UI: Buka StudentDashboardScreen(user)

    Note over M,Ledger: ALUR 2: LOGIN KE SISTEM
    M->>UI: Masukkan NIM & Password
    UI->>SVC: login(identifier, password, role)
    SVC->>Auth: POST /auth/v1/token?grant_type=password
    Auth-->>SVC: 200 OK (User Metadata, Access Token)
    SVC->>DB: GET /rest/v1/profiles?id=eq.{user_id}
    DB-->>SVC: Profil Mahasiswa Terverifikasi
    SVC-->>UI: Navigasi ke StudentDashboardScreen(user)
```

### 2.1 Mekanisme Penyimpanan Akun ke Database Supabase
1. **Tabel `auth.users`**:
   - Setiap pendaftaran mahasiswa secara otomatis didaftarkan ke layanan GoTrue Supabase dengan format email institusi `${NIM}@pnl.ac.id` dan password terenkripsi algoritma *bcrypt*.
2. **Tabel `public.profiles`**:
   - Data profil mahasiswa (`full_name`, `username`, `encrypted_nim_nip`, `prodi`, `role: 'PEMINJAM'`) tersimpan di tabel `profiles` yang berelasi langsung dengan `auth.users(id)` melalui kunci asing (*Foreign Key with Cascade*).
3. **Keamanan Row Level Security (RLS)**:
   - Mahasiswa hanya dapat membaca dan memperbarui profil mereka sendiri (`auth.uid() = id`), mencegah akses ilegal antarpengguna.

---

## 3. Fitur Utama Dashboard Pengguna Mahasiswa

Dashboard mahasiswa dirancang khusus untuk kenyamanan dan efisiensi pengguna (*User-Centric Clean Light Design*), mencakup fitur-fitur berikut:

### 3.1 Dynamic Island Status Header (Kapsul Mengambang Real-Time)
- Melayang di bagian atas tengah layar mahasiswa.
- **Kondisi 1 (Ada Kunci Aktif)**:
  - Menampilkan nama lab yang sedang digunakan (misal: `Lab RPL TIK.204 • Aktif Digunakan`).
  - Menampilkan *countdown timer* peminjaman (`Sisa Waktu: 01:45:00`).
  - Badge hijau berdenyut: `IN-USE • 2 Petugas Disahkan`.
- **Kondisi 2 (Belum Meminjam)**:
  - Menampilkan status kesiapan: `🟢 Siap Meminjam • 14 Laboratorium Terhubung`.

### 3.2 Kartu Profil & Identitas Peminjam
- Menampilkan foto avatar inisial nama mahasiswa.
- Nama lengkap mahasiswa, NIM, Program Studi (TRKJ, TRMM, TRPL, TI), dan badge resmi `Mahasiswa (Peminjam)`.
- Tombol cepat **"Pinjam Kunci"** dan tombol **"Keluar (Logout)"**.

### 3.3 Kartu Statistik Ringkas
- **Kunci Sedang Dipinjam**: Jumlah laboratorium aktif yang sedang digunakan.
- **Mekanisme Verifikasi**: Menampilkan status *Maker-Checker OK*.
- **Audit Trail Hash**: Status integritas rantai hash kriptografis SHA-256.
- **Batas Waktu Pengembalian**: Jam pengembalian yang disepakati (misal: 17:00 WIB).

### 3.4 Pelacak Status 5 Tahap (*Maker-Checker Stepper*)
Menampilkan proses verifikasi berjenjang secara visual:
1. **Tahap 1: Pengajuan Online** — Permohonan dibuat oleh mahasiswa di web.
2. **Tahap 2: Verifikasi Maker** — Petugas 1 (Asisten Lab / Staf Front-Desk) memeriksa identitas dan berkas fisik.
3. **Tahap 3: Otorisasi Checker** — Petugas 2 (PLP Senior / Kepala Lab) mencocokkan kode token dan menyerahkan kunci fisik.
4. **Tahap 4: Kunci Digunakan** — Kunci resmi aktif digunakan untuk kegiatan praktikum.
5. **Tahap 5: Pengembalian Kunci** — Pemeriksaan fisik kunci saat dikembalikan dan penguncian audit log.

### 3.5 Penampil Token QR Otorisasi Serah Terima
- Tombol **"QR Token Verifikasi"** membuka modal berisi kode QR dinamis dan teks kode token (misal: `JTIK-PNL-TIK204-VERIFIED-9831`).
- Ditunjukkan oleh mahasiswa kepada Petugas Checker saat penyerahan kunci fisik di ruang laboratorium.
- Kode QR terikat langsung dengan blok hash SHA-256 di tabel `tamper_audit_trail`.

### 3.6 Form Pengajuan Peminjaman Kunci Baru
- Modal interaktif untuk memilih:
  - Pilihan 14 Laboratorium & Ruangan JTIK PNL (TIK.101 s/d TIK.316, TDC-308).
  - Keperluan penggunaan (contoh: Praktikum Mandiri, Tugas Akhir, Uji Coba Jaringan).
  - Batas waktu pengembalian kunci menggunakan *Time Picker*.
- Data langsung tersimpan ke Supabase pada tabel `public.loan_requests` dengan status awal `PENDING_MAKER`.

### 3.7 Integrasi Langsung dengan Roster Digital PBM
- Mahasiswa dapat membuka tab **"Roster Digital"** langsung di dalam dashboard untuk mengecek apakah lab yang ingin dipinjam sedang kosong atau memiliki jadwal perkuliahan terjadwal.

---

## 4. Struktur Berkas Implementasi

```
lib/
├── models/
│   ├── user_profile.dart          # Model profil pengguna mahasiswa & role
│   └── roster_item.dart           # Model jadwal PBM laboratorium
├── services/
│   └── supabase_service.dart      # Service komunikasi Supabase Auth & REST API
├── screens/
│   ├── welcome_screen.dart        # Landing page & welcome screen
│   └── student_dashboard_screen.dart # Dashboard lengkap mahasiswa peminjam
└── widgets/
    ├── dynamic_island.dart        # Kapsul floating dynamic island
    ├── auth_dialogs.dart          # Dialog login & register terhubung Supabase
    └── roster_digital_widget.dart # Widget roster jadwal perkuliahan
```

---

## 5. Rencana Pengujian Sistem untuk Skripsi

| No | Skenario Pengujian | Langkah Pengujian | Hasil yang Diharapkan | Status |
| :---: | :--- | :--- | :--- | :---: |
| **1** | Registrasi Mahasiswa Baru | Memasukkan Nama, NIM, Prodi, Password di form pendaftaran | Akun terdaftar di `auth.users` dan profil tersimpan di `public.profiles`. Sesi otomatis terbentuk dan membuka dashboard. | **Valid** |
| **2** | Login Autentikasi | Memasukkan NIM dan Password yang terdaftar | Autentikasi Supabase berhasil, memuat profil dan riwayat pinjaman mahasiswa. | **Valid** |
| **3** | Pengajuan Kunci Lab | Memilih Lab RPL (TIK.204), keperluan, dan jam pengembalian | Rekor baru masuk ke `public.loan_requests` dengan status `PENDING_MAKER` dan memicu trigger hash SHA-256. | **Valid** |
| **4** | Tampilan QR Token | Menekan tombol "QR Token Verifikasi" | Muncul QR Code dinamis dan kode verifikasi untuk ditunjukkan ke Petugas Checker. | **Valid** |
| **5** | Integrasi Roster PBM | Membuka Roster Digital di dashboard mahasiswa | Menampilkan jadwal perkuliahan harian per ruangan lab agar mahasiswa tidak bentrok jadwal. | **Valid** |
| **6** | Logout Akun | Menekan tombol keluar dan konfirmasi | Sesi direset, token dibersihkan, dan aplikasi kembali ke layar selamat datang utama. | **Valid** |
