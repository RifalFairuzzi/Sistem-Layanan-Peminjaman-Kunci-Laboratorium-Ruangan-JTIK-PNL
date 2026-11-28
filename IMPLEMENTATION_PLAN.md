# DOKUMEN RENCANA IMPLEMENTASI (IMPLEMENTATION PLAN)
## Sistem Layanan Peminjaman Kunci Laboratorium dan Ruangan Berbasis Web
### Jurusan Teknologi Informasi dan Komputer (JTIK) — Politeknik Negeri Lhokseumawe

---

## 1. Informasi Umum Proyek & Latar Belakang Akademik

| Parameter | Keterangan |
| :--- | :--- |
| **Judul Sistem** | Sistem Informasi Layanan Peminjaman Kunci Laboratorium & Ruangan Berbasis Web Terintegrasi Keamanan Bertingkat |
| **Instansi / Program Studi** | Jurusan Teknologi Informasi dan Komputer (JTIK), Politeknik Negeri Lhokseumawe (PNL) |
| **Target Pengguna** | Mahasiswa, Dosen, Pranata Laboratorium Pendidikan (PLP) / Teknisi Lab, Petugas Administrasi, Ketua Jurusan / Koordinator Lab |
| **Fokus Keamanan Utama** | 1. Mekanisme Verifikasi Dua Petugas (*Maker-Checker Rule*)<br>2. *Tamper-Evident Cryptographic Audit Trail* (Hash-Chained Log)<br>3. Enkripsi Data Sensitif *at-Rest* (AES-256-GCM)<br>4. Pengamanan Jalur Komunikasi *in-Transit* (TLS 1.3 & HSTS) |
| **Gaya Desain Antarmuka** | *Dynamic Island Concept* (Floating Interactive Contextual Pill), *Clean Modern Light Theme* (Non-Dark, Non-Neon, Tipografi Institusional Bersih) |

### 1.1 Latar Belakang & Urgensi Masalah
Laboratorium di Jurusan TIK PNL menyimpan aset perangkat keras penting (server, perangkat jaringan Cisco/MikroTik, PC workstation, lab IoT, dan multimedia). Selama ini, tata kelola peminjaman kunci kerap menghadapi kerentanan:
1. **Pencatatan Manual / Single Point of Approval**: Peminjaman kunci sering dicatat di buku fisik atau hanya disetujui satu petugas secara sepihak, membuka celah *fraud*, kehilangan kunci tanpa kejelasan penanggung jawab, atau peminjaman fiktif.
2. **Ketiadaan Integritas Log (*Non-Repudiation*)**: Data riwayat peminjaman rentan dimanipulasi atau diubah di kemudian hari jika terjadi kehilangan inventaris laboratorium.
3. **Penyimpanan Data Terbuka**: Data identitas mahasiswa/dosen (NIM, NIP, nomor kontak) tersimpan dalam format teks biasa (*plaintext*) yang melanggar prinsip kerahasiaan data privasi (UU PDP).

Solusi yang dirancang mengombinasikan tata kelola ganda (*dual-control* / *maker-checker*), jaminan keaslian log (*tamper-evident hashing*), enkripsi basis data, serta antarmuka web modern dengan konsep **Dynamic Island** yang menyajikan status peminjaman terkini secara elegan dan interaktif.

---

## 2. Arsitektur Keamanan & Prinsip Kerja

```mermaid
flowchart TD
    subgraph ClientLayer ["Client Layer (Web Interface)"]
        UI["Clean Light UI + Dynamic Island Header"]
        Peminjam["Mahasiswa / Dosen (Requestor)"]
        Petugas1["Maker: Petugas Front-Desk / Asisten Lab"]
        Petugas2["Checker: PLP Senior / Kepala Lab"]
    end

    subgraph SecurityTransport ["Transport Security"]
        TLS["TLS 1.3 / HTTPS + HSTS + CSRF/XSS Shield"]
    end

    subgraph AppServer ["Application Backend Service"]
        AuthService["Auth & RBAC Service (JWT + Session)"]
        MakerCheckerEngine["Maker-Checker State Engine"]
        CryptoService["Crypto Service (AES-256-GCM)"]
        AuditEngine["Tamper-Evident Hash-Chain Ledger Engine"]
    end

    subgraph DatabaseLayer ["Data Layer (Secure Storage)"]
        DB[(Database Encrypted at Rest)]
        AuditLogTable[(Chained Audit Trail Blocks)]
    end

    Peminjam -->|1. Submit Request| UI
    Petugas1 -->|2. Verify Physical & Docs (Maker)| UI
    Petugas2 -->|3. Authorize Key Release (Checker)| UI
    UI -->|Encrypted Traffic| TLS
    TLS --> AuthService
    AuthService --> MakerCheckerEngine
    MakerCheckerEngine --> CryptoService
    CryptoService --> DB
    MakerCheckerEngine -->|Append Log with PrevHash| AuditEngine
    AuditEngine --> AuditLogTable
```

### 2.1 Mekanisme Verifikasi Dua Petugas (*Maker-Checker Workflow*)
Prinsip *Four-Eyes Principle* memisahkan kewenangan menjadi dua entitas independen:
1. **Maker (Petugas 1 / Asisten Lab / Front-Desk)**:
   - Memeriksa kesesuaian jadwal penggunaan lab, kartu identitas peminjam (KTM/Kartu Pegawai), surat izin pemakaian lab, dan kondisi fisik peminjam.
   - Memberikan rekomendasi persetujuan awal (*Maker Verified*).
   - **Aturan**: Petugas Maker *tidak memiliki wewenang rilis fisik* dan tidak bisa memvalidasi keputusannya sendiri.
2. **Checker (Petugas 2 / PLP Senior / Kepala Ruangan)**:
   - Melakukan tinjauan terhadap berkas dan verifikasi Maker.
   - Melakukan otorisasi final serah terima kunci fisik dengan mencocokkan *One-Time Token/QR Code Peminjaman*.
   - Menyerahkan kunci fisik kepada peminjam dan meresmikan status menjadi `IN_USE`.

### 2.2 *Tamper-Evident Audit Trail* (Rantai Hash Kriptografis)
Setiap mutasi status (Request, Maker-Approved, Checker-Approved, Return-Check, Closed) dicatat ke dalam tabel log yang dirangkai layaknya rantai blok (*hash chaining*):

$$\text{Current\_Hash} = \text{SHA256}(\text{Index} \parallel \text{Prev\_Hash} \parallel \text{Timestamp} \parallel \text{Action} \parallel \text{Actor\_ID} \parallel \text{Payload\_Hash})$$

- **Sifat Tamper-Evident**: Jika seseorang (termasuk Database Administrator) mengubah satu baris riwayat peminjaman masa lalu secara langsung di basis data, maka nilai *Current_Hash* baris tersebut tidak akan cocok lagi dengan *Prev_Hash* pada baris berikutnya. Sistem dilengkapi fitur *Integrity Self-Checker* yang otomatis mendeteksi diskrepansi data secara instan.

### 2.3 Pengamanan Komunikasi (TLS 1.3)
- Penegakan koneksi aman HTTPS dengan sertifikat TLS (Let's Encrypt / Institutional CA).
- Konfigurasi Web Server (Nginx / Cloudflare):
  - Prioritas Cipher Suite: `TLS_AES_256_GCM_SHA384`, `TLS_CHACHA20_POLY1305_SHA256`.
  - HTTP Strict Transport Security (`HSTS`) dengan `max-age=31536000; includeSubDomains; preload`.
  - Proteksi *Header*: `X-Content-Type-Options: nosniff`, `X-Frame-Options: DENY`, `Content-Security-Policy (CSP)`.

### 2.4 Enkripsi Basis Data (*Data-at-Rest*)
- **Enkripsi Kolom / Field-Level Encryption (AES-256-GCM)**:
  - Data pribadi (PII): `NIM/NIP`, `No_WhatsApp`, `Kontak_Darurat`, `Keperluan_Khusus`, dan `Digital_Signature_Token` dienkripsi sebelum disimpan ke dalam kolom database menggunakan algoritma *Advanced Encryption Standard* (AES) mode *Galois/Counter Mode* (GCM) yang memberikan kerahasiaan sekaligus integritas (*authenticated encryption*).
  - *Initialization Vector (IV)* acak 12-byte digenerasi untuk setiap *field* agar cipher text selalu berbeda.

---

## 3. Desain Antarmuka: Konsep *Dynamic Island* (Light Theme)

### 3.1 Filosofi Visual
- **Menghindari Gelap / Neon**: Tidak menggunakan warna hitam pekat (*true dark mode*), tidak menggunakan efek *neon glow* (cyberpunk/gamer style) yang melelahkan mata staf administrasi.
- **Modern Clean Light**: Tampilan berbasis warna terang yang profesional, bersih, berstandar korporat/akademik, dengan kontras rasio WCAG AAA.
- **Palet Warna**:
  - **Background**: Soft Canvas `#F8FAFC` (Slate 50) & Surface Card `#FFFFFF`.
  - **Brand Utama PNL**: Royal Deep Blue `#1E3A8A` (Elegan, kredibel) & Cyan Accent `#0284C7`.
  - **Warna Indikator Status**:
    - *Pending Maker*: Amber `#D97706` (Soft Warning).
    - *Pending Checker*: Indigo `#4F46E5` (Secondary Step).
    - *Active In-Use*: Emerald `#059669` (Safe Active).
    - *Overdue / Alert*: Rose `#E11D48` (Critical Notice).
  - **Teks**: Slate 900 `#0F172A` (Heading utama) & Slate 600 `#475569` (Body text).
  - **Border & Shadow**: Slate 200 `#E2E8F0` dengan *subtle shadow* `rgba(15, 23, 42, 0.05) 0px 4px 20px`.

### 3.2 Spesifikasi Komponen "Dynamic Island"
Komponen *Dynamic Island* berupa kapsul/pill interaktif yang melayang (*floating*) di bagian atas layar:
1. **State Ringkas (Idle / Compact)**:
   - Menampilkan ikon kunci lab, nama ruangan yang sedang aktif dipinjam, dan *countdown timer* peminjaman.
   - Contoh: `[ 🔑 Lab Jaringan 2 | Sisa Waktu: 01:24:15 | Status: In-Use 🟢 ]`
2. **State Interaksi (Expanded on Tap/Hover)**:
   - Kapsul melebar secara mulus (*smooth transition animation* 300ms cubic-bezier).
   - Menampilkan:
     - Foto & Nama Peminjam
     - Profil Petugas Maker & Checker yang mengesahkan
     - Tombol cepat: "Minta Perpanjangan", "Ajukan Pengembalian Kunci", atau "Lihat QR Token Verifikasi".

---

## 4. Struktur Database & Model Entitas

```mermaid
erDiagram
    USERS ||--o{ LOAN_REQUESTS : "initiates"
    USERS ||--o{ MAKER_CHECKER_LOGS : "verifies"
    ROOMS_KEYS ||--o{ LOAN_REQUESTS : "assigned_to"
    LOAN_REQUESTS ||--o{ MAKER_CHECKER_LOGS : "tracks"
    LOAN_REQUESTS ||--o{ TAMPER_AUDIT_TRAIL : "records"

    USERS {
        uuid id PK
        string role "ADMIN, MAKER, CHECKER, PEMINJAM"
        string username
        string password_hash
        text encrypted_nim_nip "AES-256-GCM"
        text encrypted_phone "AES-256-GCM"
        string full_name
        timestamp created_at
    }

    ROOMS_KEYS {
        uuid id PK
        string room_code "LAB-TIK-01"
        string room_name "Lab Rekayasa Perangkat Lunak"
        string key_rfid_code
        string status "AVAILABLE, RESERVED, IN_USE, MAINTENANCE"
        string building "Gedung Utama JTIK Lt. 2"
    }

    LOAN_REQUESTS {
        uuid id PK
        uuid user_id FK
        uuid room_key_id FK
        timestamp start_time
        timestamp expected_return_time
        timestamp actual_return_time
        string current_status "PENDING_MAKER, PENDING_CHECKER, ACTIVE, RETURN_MAKER, RETURN_CHECKER, CLOSED, REJECTED"
        text encrypted_purpose "AES-256-GCM"
        string verification_token_hash
        timestamp created_at
    }

    MAKER_CHECKER_LOGS {
        uuid id PK
        uuid loan_request_id FK
        uuid maker_id FK
        timestamp maker_timestamp
        string maker_decision "VERIFIED / REJECTED"
        text maker_notes
        uuid checker_id FK
        timestamp checker_timestamp
        string checker_decision "APPROVED / REJECTED"
        text checker_notes
    }

    TAMPER_AUDIT_TRAIL {
        bigint block_index PK
        string prev_hash "64-char SHA256"
        string current_hash "64-char SHA256"
        timestamp timestamp
        string action_type
        uuid actor_id
        text payload_summary
        string signature
    }
```

---

## 5. Tahapan Rencana Kerja Implementasi (WBS & Timeline)

Rencana implementasi dirancang dalam **5 Fase Kerja** terstruktur:

| Fase | Durasi | Sasaran & Deliverables Utama |
| :--- | :--- | :--- |
| **Fase 1: Analisis Kebutuhan & Perancangan** | Minggu 1 - 2 | - Wawancara PLP/Teknisi JTIK PNL & inventarisasi kunci lab.<br>- Desain SRS (Software Requirement Specification) & Use Case.<br>- Desain ERD Database & Spesifikasi Algoritma Hash Chain.<br>- Desain High-Fidelity UI/UX (Figma) mengadopsi Dynamic Island Light Theme. |
| **Fase 2: Backend Core & Keamanan Kriptografis** | Minggu 3 - 5 | - Setup environment backend & Database migration.<br>- Implementasi modul Enkripsi Field-Level AES-256-GCM.<br>- Engine Maker-Checker State Machine & aturan hak akses (RBAC).<br>- Engine Audit Trail Hash Chaining dengan verifikator integritas berkala. |
| **Fase 3: Frontend Web Development (Flutter Web / Modern Framework)** | Minggu 6 - 8 | - Pembuatan Shell Layout Responsive (Clean Light Theme PNL).<br>- Pembuatan komponen *Dynamic Island Widget* interaktif (animasi ekspansi, status realtime, countdown).<br>- Modul Pengajuan Peminjaman, Dashboard Maker, Dashboard Checker, & Modul Verifikasi Pengembalian.<br>- Integrasi Web Camera QR Scanner untuk serah terima kunci. |
| **Fase 4: Pengujian & Audit Keamanan** | Minggu 9 - 10 | - *Black-Box Testing* alur kerja Maker-Checker.<br>- *Tamper-Simulation Test*: Mengubah data basis data secara paksa dan memverifikasi alarm deteksi anomali hash.<br>- *TLS Configuration Audit* (SSL Labs Grade A test).<br>- *User Acceptance Testing (UAT)* bersama staf teknisi & mahasiswa JTIK. |
| **Fase 5: Deployment & Dokumentasi Skripsi** | Minggu 11 - 12 | - Deployment ke server kampus / VPS Linux Ubuntu dengan Nginx Reverse Proxy & SSL Let's Encrypt.<br>- Penyusunan Buku Pedoman Pengoperasian (Manual Book).<br>- Finalisasi Bab 4 & Bab 5 Naskah Skripsi beserta lampiran hasil uji. |

---

## 6. Contoh Arsitektur Kode (Reference Implementation)

### 6.1 Algoritma *Tamper-Evident Hash Chaining* (Dart / Backend Service)

```dart
import 'dart:convert';
import 'package:crypto/crypto.dart';

class AuditLogBlock {
  final int index;
  final String prevHash;
  final DateTime timestamp;
  final String action;
  final String actorId;
  final Map<String, dynamic> payload;
  final String currentHash;

  AuditLogBlock({
    required this.index,
    required this.prevHash,
    required this.timestamp,
    required this.action,
    required this.actorId,
    required this.payload,
    required this.currentHash,
  });

  static String calculateHash({
    required int index,
    required String prevHash,
    required DateTime timestamp,
    required String action,
    required String actorId,
    required Map<String, dynamic> payload,
  }) {
    final rawData = '$index|$prevHash|${timestamp.toIso8601String()}|$action|$actorId|${jsonEncode(payload)}';
    return sha256.convert(utf8.encode(rawData)).toString();
  }

  static bool verifyBlockChain(List<AuditLogBlock> chain) {
    for (int i = 1; i < chain.length; i++) {
      final current = chain[i];
      final previous = chain[i - 1];

      // Verifikasi keterkaitan hash sebelumnya
      if (current.prevHash != previous.currentHash) {
        return false; // Rantai telah dimanipulasi!
      }

      // Verifikasi keaslian hash blok saat ini
      final recalculated = calculateHash(
        index: current.index,
        prevHash: current.prevHash,
        timestamp: current.timestamp,
        action: current.action,
        actorId: current.actorId,
        payload: current.payload,
      );

      if (current.currentHash != recalculated) {
        return false; // Konten blok telah diubah!
      }
    }
    return true; // Rantai valid dan otentik
  }
}
```

### 6.2 Widget UI *Dynamic Island* (Flutter Web Light Style)

```dart
import 'package:flutter/material.dart';

class DynamicIslandKeyStatus extends StatefulWidget {
  final String roomName;
  final String remainingTime;
  final String status;
  final String makerName;
  final String checkerName;

  const DynamicIslandKeyStatus({
    super.key,
    required this.roomName,
    required this.remainingTime,
    required this.status,
    required this.makerName,
    required this.checkerName,
  });

  @override
  State<DynamicIslandKeyStatus> createState() => _DynamicIslandKeyStatusState();
}

class _DynamicIslandKeyStatusState extends State<DynamicIslandKeyStatus> {
  bool isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
        width: isExpanded ? 520 : 380,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(isExpanded ? 24 : 40),
          border: Border.all(color: const Color(0xFFE2E8F0), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF0F172A).withOpacity(0.08),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: InkWell(
          onTap: () => setState(() => isExpanded = !isExpanded),
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header Row (Compact View)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Icon(Icons.vpn_key_rounded, color: Color(0xFF1E3A8A), size: 18),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.roomName,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          Text(
                            'Sisa Waktu: ${widget.remainingTime}',
                            style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFECFDF5),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFA7F3D0)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(width: 6, height: 6, decoration: const BoxDecoration(color: Color(0xFF059669), shape: BoxShape.circle)),
                        const SizedBox(width: 6),
                        Text(widget.status, style: const TextStyle(color: Color(0xFF065F46), fontSize: 11, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                ],
              ),
              // Expanded Detail
              if (isExpanded) ...[
                const Divider(height: 24, color: Color(0xFFF1F5F9)),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Maker (Pemeriksa): ${widget.makerName}', style: const TextStyle(fontSize: 12, color: Color(0xFF475569))),
                    Text('Checker (Otorisasi): ${widget.checkerName}', style: const TextStyle(fontSize: 12, color: Color(0xFF475569))),
                  ],
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1E3A8A),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: const Icon(Icons.assignment_return_rounded, size: 16),
                  label: const Text('Proses Pengembalian Kunci'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
```

---

## 7. Rencana Pengujian & Indikator Keberhasilan Skripsi

1. **Uji Validasi Maker-Checker**:
   - Memastikan kunci tidak dapat dikeluarkan (*state* `ACTIVE`) jika hanya ada *approval* dari Maker tanpa otorisasi Checker.
   - Memastikan pengguna dengan hak akses Maker tidak bisa berperan ganda sebagai Checker pada transaksi yang sama.
2. **Uji Integritas Audit Trail (*Tamper Detection*)**:
   - Skrip pengujian otomatis melakukan *query injection update* ke tabel log.
   - Sistem mendeteksi *broken hash chain* secara langsung dalam hitungan milidetik dan menandai log tersebut sebagai `TAMPERED_WARNING`.
3. **Uji Kriptografi Basis Data**:
   - Inspeksi langsung pada tabel *raw database* membuktikan bahwa data `NIM`, `NIP`, dan kontak tidak terbaca (terenkripsi *ciphertext* acak).
4. **Uji Keamanan Transport TLS**:
   - Memperoleh evaluasi konfigurasi minimal grade A pada pengujian SSL/TLS.
5. **Uji Penerimaan Pengguna (*User Acceptance Test*)**:
   - Pengukuran kepuasan antarmuka menggunakan kuesioner *System Usability Scale* (SUS) kepada staf teknisi dan mahasiswa JTIK dengan target skor minimal 75 (*Good/Acceptable*).
