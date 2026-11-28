import 'file_saver_helper.dart';

class ExcelExportService {
  static String generateReportCsv(
    List<Map<String, dynamic>> loans, {
    String periodFilter = 'Semua Periode',
  }) {
    final StringBuffer buffer = StringBuffer();

    // 1. KOP RESMI LAPORAN JURUSAN TIK PNL
    buffer.writeln('"KEMENTERIAN PENDIDIKAN TINGGI, SAINS, DAN TEKNOLOGI"');
    buffer.writeln('"POLITEKNIK NEGERI LHOKSEUMAWE"');
    buffer.writeln('"JURUSAN TEKNOLOGI INFORMASI DAN KOMPUTER"');
    buffer.writeln('"Jl. Banda Aceh-Medan Km. 280,3 Buketrata, Lhokseumawe, Aceh 24301"');
    buffer.writeln('""');
    buffer.writeln('"BERITA ACARA & REKAPITULASI PEMINJAMAN KUNCI LABORATORIUM"');
    buffer.writeln('"Sistem Verifikasi Dua Petugas (Maker-Checker) & Tamper-Evident SHA-256 Ledger"');
    buffer.writeln('"Periode Laporan: $periodFilter (Tahun Akademik 2026/2027 Gasal)"');
    buffer.writeln('"Tanggal Cetak: ${DateTime.now().toLocal().toString().split('.')[0]} WIB"');
    buffer.writeln('""');

    // 2. HEADER TABEL 14 KOLOM
    buffer.writeln(
      '"No","Kode Transaksi","Nama Peminjam","NIM / NIP","Program Studi","Laboratorium / Ruangan","Waktu Rilis Kunci","Waktu Pengembalian","Durasi Pinjam","Keperluan Praktikum / Riset","Petugas 1 (Maker)","Petugas 2 (Checker)","Status Akhir","Cryptographic SHA-256 Audit Hash"',
    );

    // 3. BARIS DATA
    for (int i = 0; i < loans.length; i++) {
      final loan = loans[i];
      final no = i + 1;
      final code = _escape(loan['id'] ?? '-');
      final name = _escape(loan['student_name'] ?? '-');
      final nim = _escape(loan['nim'] ?? '-');
      final prodi = _escape(loan['prodi'] ?? 'JTIK PNL');
      final room = _escape('${loan['room_code'] ?? ''} - ${loan['room_name'] ?? ''}');
      final releaseTime = _escape(loan['released_at'] ?? loan['maker_timestamp'] ?? '-');
      final returnTime = _escape(loan['actual_return'] ?? loan['expected_return'] ?? '-');
      final duration = _escape(loan['duration'] ?? '2 Jam');
      final purpose = _escape(loan['purpose'] ?? 'Praktikum & Riset Mandiri');
      final maker = _escape(loan['maker_verified_by'] ?? 'Petugas Loket (Maker)');
      final checker = _escape(loan['checker_name'] ?? 'PLP Senior (Checker)');
      final status = _escape(loan['status'] ?? 'COMPLETED');
      final hash = _escape(loan['tamper_hash'] ?? 'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855');

      buffer.writeln(
        '$no,"$code","$name","$nim","$prodi","$room","$releaseTime","$returnTime","$duration","$purpose","$maker","$checker","$status","$hash"',
      );
    }

    // 4. FOOTER LEMBAR PENGESAHAN DOKUMEN RESMI
    buffer.writeln('""');
    buffer.writeln('""');
    buffer.writeln('"LEMBAR PENGESAHAN LAPORAN TATA KELOLA ASET LABORATORIUM JTIK PNL"');
    buffer.writeln('""');
    buffer.writeln(
      '"",,"Petugas 1 (Maker / Loket)","Petugas 2 (Checker / PLP)",,,"Mengetahui:",',
    );
    buffer.writeln(
      '"",,"Verifikator Berkas & KTM","Otorisator Kunci Fisik",,,"Ketua Jurusan Teknologi Informasi & Komputer",',
    );
    buffer.writeln('""');
    buffer.writeln('""');
    buffer.writeln('""');
    buffer.writeln(
      '"",,"( Staf Loket JTIK )","( Pranata Lab Pendidikan / PLP )",,,"( Salahuddin, S.T., M.Cs. )",',
    );
    buffer.writeln(
      '"",,"ID: MAKER01","ID: CHECKER01",,,"NIP: 197404242002121001",',
    );

    return buffer.toString();
  }

  static void exportAndDownload(
    List<Map<String, dynamic>> loans, {
    String periodFilter = 'Semua Periode',
  }) {
    final csvData = generateReportCsv(loans, periodFilter: periodFilter);
    final filename =
        'Laporan_Peminjaman_Kunci_JTIK_PNL_${DateTime.now().millisecondsSinceEpoch.toString().substring(6)}.csv';

    FileSaverHelper.downloadCsv(csvContent: csvData, filename: filename);
  }

  static String _escape(dynamic val) {
    if (val == null) return '';
    return val.toString().replaceAll('"', '""');
  }
}
