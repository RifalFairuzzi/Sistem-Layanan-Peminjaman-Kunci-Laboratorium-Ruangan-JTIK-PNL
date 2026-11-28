// PDF Report Service — menghasilkan HTML siap cetak dengan logo PNL tertanam (base64),
// KOP resmi JTIK PNL, 14 kolom (tanpa Lemari & Slot), dan lembar pengesahan 3 pihak.
// Halaman HTML dibuka di tab baru; browser menjalankan window.print() otomatis
// sehingga petugas tinggal memilih "Save as PDF" (orientasi Landscape, A4).

class PdfReportService {
  // ── Logo PNL (base64 JPEG — tertanam langsung agar bisa dibuka dari blob URL) ──
  static const String _logoBase64 =
      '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';

  static String generatePdfHtml(
    List<Map<String, dynamic>> loans, {
    String periodFilter = 'Semua Periode',
  }) {
    final now = DateTime.now().toLocal();
    final printDate =
        '${_dd(now.day)}/${_dd(now.month)}/${now.year} ${_dd(now.hour)}:${_dd(now.minute)} WIB';

    final rowsHtml = StringBuffer();
    for (int i = 0; i < loans.length; i++) {
      final loan = loans[i];
      final hash = loan['tamper_hash']?.toString() ?? 'e3b0c44298fc1c149afb';
      final hashShort = hash.length > 20 ? '${hash.substring(0, 20)}...' : hash;
      final rowBg = i.isEven ? '#F8FAFC' : '#FFFFFF';
      rowsHtml.write('''
        <tr style="background-color:$rowBg;">
          <td style="text-align:center;">${i + 1}</td>
          <td>${_esc(loan['id'])}</td>
          <td>${_esc(loan['student_name'])}</td>
          <td>${_esc(loan['nim'])}</td>
          <td>${_esc(loan['prodi'])}</td>
          <td>${_esc(loan['room_code'])} - ${_esc(loan['room_name'])}</td>
          <td>${_esc(loan['released_at'] ?? loan['maker_timestamp'])}</td>
          <td>${_esc(loan['actual_return'] ?? loan['expected_return'])}</td>
          <td style="text-align:center;">${_esc(loan['duration'])}</td>
          <td>${_esc(loan['purpose'])}</td>
          <td>${_esc(loan['maker_verified_by'])}</td>
          <td>${_esc(loan['checker_name'])}</td>
          <td style="text-align:center;font-weight:700;color:${_statusColor(loan['status']?.toString())};">${_esc(loan['status'])}</td>
          <td style="font-family:monospace;font-size:7pt;color:#64748B;">$hashShort</td>
        </tr>''');
    }

    return '''<!DOCTYPE html>
<html lang="id">
<head>
  <meta charset="UTF-8"/>
  <title>Laporan Peminjaman Kunci Lab JTIK PNL</title>
  <style>
    @page { size: A4 landscape; margin: 12mm 10mm; }
    * { box-sizing: border-box; margin: 0; padding: 0; }
    body { font-family: Arial, sans-serif; font-size: 9pt; color: #0F172A; background: #fff; }

    /* ═══════════════════════════════ KOP ═══════════════════════════════ */
    .kop-wrapper {
      display: flex; align-items: center;
      border-bottom: 3px solid #1E3A8A;
      padding-bottom: 10px; margin-bottom: 10px;
    }
    .kop-logo {
      width: 72px; height: 72px; margin-right: 16px;
      flex-shrink: 0;
      object-fit: contain;
    }
    .kop-line { width: 2px; background: #1E3A8A; height: 60px; margin-right: 16px; flex-shrink: 0; }
    .kop-text { flex: 1; }
    .kop-text .row1 { font-size: 8pt; font-weight: 400; color: #1E3A8A; text-transform: uppercase; letter-spacing: 0.3px; }
    .kop-text .row2 { font-size: 14pt; font-weight: 900; color: #EAB308; text-transform: uppercase; letter-spacing: 0.8px; line-height: 1.1; }
    .kop-text .row3 { font-size: 9pt; font-weight: 700; color: #1E3A8A; text-transform: uppercase; margin-top: 1px; }
    .kop-text .row4 { font-size: 7.5pt; color: #64748B; margin-top: 3px; }

    /* ══════════════════════════ JUDUL LAPORAN ══════════════════════════ */
    .report-title { text-align: center; margin: 10px 0 6px; }
    .report-title h3 { font-size: 10.5pt; font-weight: 900; text-transform: uppercase; color: #0F172A; letter-spacing: 0.3px; }
    .report-meta { font-size: 7.5pt; color: #475569; margin-top: 3px; }
    .meta-divider { margin: 0 6px; color: #CBD5E1; }

    /* ═══════════════════════════ TABEL DATA ═══════════════════════════ */
    table { width: 100%; border-collapse: collapse; margin-top: 10px; }
    thead tr th {
      background-color: #1E3A8A; color: #FFFFFF;
      padding: 6px 5px; font-size: 7.5pt; font-weight: 700;
      border: 1px solid #1D4ED8; text-align: left; white-space: nowrap;
    }
    tbody tr td {
      border: 1px solid #CBD5E1; padding: 5px; font-size: 7.5pt; vertical-align: top;
    }
    tbody tr:last-child td { border-bottom: 2px solid #94A3B8; }
    tbody tr:hover td { background-color: #EFF6FF !important; }

    /* ══════════════════════════ LEMBAR PENGESAHAN ══════════════════════ */
    .signature-section {
      margin-top: 22px; padding-top: 12px;
      border-top: 1.5px solid #CBD5E1;
      page-break-inside: avoid;
    }
    .signature-section h4 {
      font-size: 9pt; font-weight: 900; text-align: center;
      text-transform: uppercase; color: #1E3A8A; margin-bottom: 18px;
      letter-spacing: 0.5px;
    }
    .signature-cols { display: flex; justify-content: space-around; align-items: flex-start; }
    .sig-col { text-align: center; width: 30%; }
    .sig-col .sig-role { font-size: 8pt; color: #475569; line-height: 1.4; }
    .sig-col .sig-line {
      border-bottom: 1px solid #334155; margin: 38px 10px 6px;
    }
    .sig-col .sig-name { font-size: 9pt; font-weight: 700; color: #0F172A; }
    .sig-col .sig-id { font-size: 7.5pt; color: #64748B; margin-top: 2px; }
    .sig-col.kajur .sig-role { font-weight: 700; color: #1E3A8A; }
    .sig-col.kajur .sig-name { color: #1E3A8A; }

    /* ══════════════════════════ FOOTER CETAK ══════════════════════════ */
    .print-footer {
      text-align: center; margin-top: 10px; font-size: 7pt;
      color: #94A3B8; border-top: 1px solid #E2E8F0; padding-top: 6px;
    }

    /* ══════════════════════════════ PRINT ══════════════════════════════ */
    @media print {
      body { -webkit-print-color-adjust: exact; print-color-adjust: exact; }
      .no-print { display: none !important; }
    }

    /* ═══════════════════════════ TOMBOL CETAK ══════════════════════════ */
    .print-btn-bar {
      text-align: right; margin-bottom: 12px; padding: 8px 0;
      border-bottom: 1px dashed #CBD5E1;
    }
    .print-btn {
      background: linear-gradient(135deg, #1E3A8A, #0284C7);
      color: white; border: none;
      padding: 9px 22px; border-radius: 8px;
      font-size: 9pt; font-weight: 700; cursor: pointer;
      box-shadow: 0 3px 10px rgba(30,58,138,0.3);
    }
    .print-hint { color: #64748B; margin-left: 12px; font-size: 8pt; }
  </style>
</head>
<body>

  <!-- TOMBOL CETAK (tidak muncul saat dicetak) -->
  <div class="print-btn-bar no-print">
    <button class="print-btn" onclick="window.print()">🖨️ Cetak / Simpan sebagai PDF</button>
    <span class="print-hint">Pilih orientasi <b>Landscape</b> → <b>Save as PDF</b></span>
  </div>

  <!-- KOP RESMI -->
  <div class="kop-wrapper">
    <img class="kop-logo" src="data:image/jpeg;base64,$_logoBase64" alt="Logo PNL"/>
    <div class="kop-line"></div>
    <div class="kop-text">
      <div class="row1">Kementerian Pendidikan Tinggi, Sains, dan Teknologi</div>
      <div class="row2">Politeknik Negeri Lhokseumawe</div>
      <div class="row3">Jurusan Teknologi Informasi dan Komputer</div>
      <div class="row4">Jl. Banda Aceh–Medan Km. 280,3 Buketrata, Lhokseumawe, Aceh 24301 &nbsp;|&nbsp; Telepon: (0645) 42785</div>
    </div>
  </div>

  <!-- JUDUL -->
  <div class="report-title">
    <h3>Berita Acara &amp; Rekapitulasi Peminjaman Kunci Laboratorium &amp; Ruangan</h3>
    <div class="report-meta">
      <span>Sistem Verifikasi Dua Petugas (Maker-Checker) &amp; Tamper-Evident SHA-256 Ledger</span>
      <span class="meta-divider">|</span>
      <span>Periode: $periodFilter (Tahun Akademik 2026/2027 Gasal)</span>
      <span class="meta-divider">|</span>
      <span>Tanggal Cetak: $printDate</span>
    </div>
  </div>

  <!-- TABEL DATA (14 kolom — tanpa Lemari & Slot) -->
  <table>
    <thead>
      <tr>
        <th style="width:3%;">No</th>
        <th style="width:10%;">Kode Transaksi</th>
        <th style="width:9%;">Nama Peminjam</th>
        <th style="width:8%;">NIM / NIP</th>
        <th style="width:10%;">Program Studi</th>
        <th style="width:10%;">Laboratorium</th>
        <th style="width:8%;">Waktu Rilis</th>
        <th style="width:8%;">Waktu Kembali</th>
        <th style="width:5%;">Durasi</th>
        <th style="width:9%;">Keperluan</th>
        <th style="width:7%;">Maker</th>
        <th style="width:7%;">Checker</th>
        <th style="width:5%;">Status</th>
        <th style="width:11%;">SHA-256 Hash</th>
      </tr>
    </thead>
    <tbody>
      $rowsHtml
    </tbody>
  </table>

  <!-- LEMBAR PENGESAHAN -->
  <div class="signature-section">
    <h4>Lembar Pengesahan Laporan Tata Kelola Aset Laboratorium JTIK PNL</h4>
    <div class="signature-cols">
      <div class="sig-col">
        <div class="sig-role">Petugas 1 (Maker / Loket)<br/>Verifikator Berkas &amp; KTM</div>
        <div class="sig-line"></div>
        <div class="sig-name">( Staf Loket JTIK )</div>
        <div class="sig-id">ID: MAKER01</div>
      </div>
      <div class="sig-col">
        <div class="sig-role">Petugas 2 (Checker / PLP)<br/>Otorisator Kunci Fisik</div>
        <div class="sig-line"></div>
        <div class="sig-name">( Pranata Lab Pendidikan / PLP )</div>
        <div class="sig-id">ID: CHECKER01</div>
      </div>
      <div class="sig-col kajur">
        <div class="sig-role">Mengetahui:<br/>Ketua Jurusan Teknologi Informasi &amp; Komputer</div>
        <div class="sig-line"></div>
        <div class="sig-name">Salahuddin, S.T., M.Cs.</div>
        <div class="sig-id">NIP: 197404242002121001</div>
      </div>
    </div>
  </div>

  <div class="print-footer">
    Dokumen ini digenerate secara otomatis oleh Sistem Layanan Peminjaman Kunci Lab JTIK PNL &nbsp;&bull;&nbsp; Tamper-Evident SHA-256 Audit Trail &nbsp;&bull;&nbsp; TLS 1.3 Encrypted
  </div>

  <script>
    window.onload = function() {
      setTimeout(function() { window.print(); }, 600);
    };
  </script>
</body>
</html>''';
  }

  static String _esc(dynamic val) {
    if (val == null) return '-';
    return val.toString()
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;');
  }

  static String _dd(int n) => n.toString().padLeft(2, '0');

  static String _statusColor(String? status) {
    switch (status) {
      case 'COMPLETED': return '#166534';
      case 'ACTIVE_IN_USE': return '#1D4ED8';
      case 'REJECTED': return '#DC2626';
      default: return '#92400E';
    }
  }
}
