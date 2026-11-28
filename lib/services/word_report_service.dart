class WordReportService {
  /// Menghasilkan dokumen XML WordprocessingML (.doc) yang dapat dibuka
  /// di Microsoft Word, LibreOffice Writer, dan Google Docs.
  static String generateWordXml(
    List<Map<String, dynamic>> loans, {
    String periodFilter = 'Semua Periode',
  }) {
    final now = DateTime.now().toLocal();
    final printDate =
        '${_dd(now.day)}/${_dd(now.month)}/${now.year} ${_dd(now.hour)}:${_dd(now.minute)} WIB';

    final rowsXml = StringBuffer();
    for (int i = 0; i < loans.length; i++) {
      final loan = loans[i];
      final hash = loan['tamper_hash']?.toString() ?? 'e3b0c44298fc1c149afb';
      final hashShort = hash.length > 24 ? '${hash.substring(0, 24)}...' : hash;
      final rowBg = i.isEven ? 'D8E4F0' : 'FFFFFF'; // alternating row
      rowsXml.write(_wordRow([
        '${i + 1}',
        loan['id']?.toString() ?? '-',
        loan['student_name']?.toString() ?? '-',
        loan['nim']?.toString() ?? '-',
        loan['prodi']?.toString() ?? '-',
        '${loan['room_code'] ?? ''} - ${loan['room_name'] ?? ''}',
        loan['cabinet_slot']?.toString() ?? '-',
        loan['released_at']?.toString() ?? loan['maker_timestamp']?.toString() ?? '-',
        loan['actual_return']?.toString() ?? loan['expected_return']?.toString() ?? '-',
        loan['duration']?.toString() ?? '-',
        loan['purpose']?.toString() ?? '-',
        loan['maker_verified_by']?.toString() ?? '-',
        loan['checker_name']?.toString() ?? '-',
        loan['status']?.toString() ?? '-',
        hashShort,
      ], rowBg: rowBg));
    }

    return '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<?mso-application progid="Word.Document"?>
<w:wordDocument
  xmlns:w="http://schemas.microsoft.com/office/word/2003/wordml"
  xmlns:wx="http://schemas.microsoft.com/office/word/2003/auxHint"
  xmlns:o="urn:schemas-microsoft-com:office:office"
  w:macrosPresent="no" w:embeddedObjPresent="no" w:ocxPresent="no">
  <o:DocumentProperties>
    <o:Title>Laporan Peminjaman Kunci Laboratorium JTIK PNL</o:Title>
    <o:Author>Sistem Peminjaman Kunci JTIK PNL (Checker)</o:Author>
  </o:DocumentProperties>
  <w:fonts>
    <w:defaultFonts w:ascii="Arial" w:fareast="Arial" w:h-ansi="Arial" w:cs="Arial"/>
  </w:fonts>
  <w:styles>
    <w:style w:type="paragraph" w:styleId="Normal">
      <w:name w:val="Normal"/>
      <w:rPr><w:sz w:val="18"/><w:sz-cs w:val="18"/></w:rPr>
    </w:style>
    <w:style w:type="paragraph" w:styleId="Heading1">
      <w:name w:val="heading 1"/>
      <w:rPr>
        <w:color w:val="1E3A8A"/>
        <w:sz w:val="24"/>
        <w:b/>
      </w:rPr>
    </w:style>
  </w:styles>
  <w:body>
    <!-- ═══════════════════════════════ KOP RESMI ═══════════════════════════════ -->
    ${_wordPara('KEMENTERIAN PENDIDIKAN TINGGI, SAINS, DAN TEKNOLOGI', bold: true, size: 20, color: '1E3A8A', align: 'center')}
    ${_wordPara('POLITEKNIK NEGERI LHOKSEUMAWE', bold: true, size: 24, color: '1E3A8A', align: 'center')}
    ${_wordPara('JURUSAN TEKNOLOGI INFORMASI DAN KOMPUTER', bold: true, size: 20, color: '1E3A8A', align: 'center')}
    ${_wordPara('Jl. Banda Aceh–Medan Km. 280,3 Buketrata, Lhokseumawe, Aceh 24301', size: 16, color: '475569', align: 'center')}
    ${_wordPara('', size: 10)}
    ${_wordHRule()}
    ${_wordPara('BERITA ACARA &amp; REKAPITULASI PEMINJAMAN KUNCI LABORATORIUM &amp; RUANGAN', bold: true, size: 20, align: 'center')}
    ${_wordPara('Sistem Verifikasi Dua Petugas (Maker-Checker) &amp; Tamper-Evident SHA-256 Ledger', size: 16, color: '475569', align: 'center')}
    ${_wordPara('Periode Laporan: $periodFilter (Tahun Akademik 2026/2027 Gasal)', size: 16, color: '475569', align: 'center')}
    ${_wordPara('Tanggal Cetak: $printDate', size: 16, color: '475569', align: 'center')}
    ${_wordPara('', size: 10)}

    <!-- ═══════════════════════════════ TABEL DATA ═══════════════════════════════ -->
    <w:tbl>
      <w:tblPr>
        <w:tblStyle w:val="TableGrid"/>
        <w:tblW w:w="0" w:type="auto"/>
        <w:tblBorders>
          <w:top w:val="single" w:sz="4" w:color="1E3A8A"/>
          <w:left w:val="single" w:sz="4" w:color="1E3A8A"/>
          <w:bottom w:val="single" w:sz="4" w:color="1E3A8A"/>
          <w:right w:val="single" w:sz="4" w:color="1E3A8A"/>
          <w:insideH w:val="single" w:sz="4" w:color="CBD5E1"/>
          <w:insideV w:val="single" w:sz="4" w:color="CBD5E1"/>
        </w:tblBorders>
        <w:tblLayout w:type="fixed"/>
      </w:tblPr>

      <!-- HEADER ROW -->
      <w:tr>
        <w:trPr><w:tblHeader/><w:shd w:val="clear" w:color="auto" w:fill="1E3A8A"/></w:trPr>
        ${_wordHeaderCell('No')}
        ${_wordHeaderCell('Kode Transaksi')}
        ${_wordHeaderCell('Nama Peminjam')}
        ${_wordHeaderCell('NIM / NIP')}
        ${_wordHeaderCell('Program Studi')}
        ${_wordHeaderCell('Laboratorium')}
        ${_wordHeaderCell('Lemari & Slot')}
        ${_wordHeaderCell('Waktu Rilis')}
        ${_wordHeaderCell('Waktu Kembali')}
        ${_wordHeaderCell('Durasi')}
        ${_wordHeaderCell('Keperluan')}
        ${_wordHeaderCell('Maker')}
        ${_wordHeaderCell('Checker')}
        ${_wordHeaderCell('Status')}
        ${_wordHeaderCell('SHA-256 Hash')}
      </w:tr>

      <!-- DATA ROWS -->
      $rowsXml
    </w:tbl>

    ${_wordPara('', size: 12)}
    ${_wordHRule()}

    <!-- ══════════════════════════ LEMBAR PENGESAHAN ══════════════════════════ -->
    ${_wordPara('LEMBAR PENGESAHAN LAPORAN TATA KELOLA ASET LABORATORIUM JTIK PNL', bold: true, size: 18, color: '1E3A8A', align: 'center')}
    ${_wordPara('', size: 10)}

    <w:tbl>
      <w:tblPr>
        <w:tblW w:w="0" w:type="auto"/>
        <w:tblBorders>
          <w:top w:val="none"/><w:left w:val="none"/>
          <w:bottom w:val="none"/><w:right w:val="none"/>
          <w:insideH w:val="none"/><w:insideV w:val="none"/>
        </w:tblBorders>
      </w:tblPr>
      <w:tr>
        <w:tc><w:tcPr><w:tcW w:w="33" w:type="pct"/></w:tcPr>
          ${_wordPara('Petugas 1 (Maker / Loket)', size: 16, align: 'center')}
          ${_wordPara('Verifikator Berkas &amp; KTM', size: 15, color: '475569', align: 'center')}
          ${_wordPara('', size: 36)}
          ${_wordPara('( Staf Loket JTIK )', bold: true, size: 16, align: 'center')}
          ${_wordPara('ID: MAKER01', size: 15, color: '64748B', align: 'center')}
        </w:tc>
        <w:tc><w:tcPr><w:tcW w:w="33" w:type="pct"/></w:tcPr>
          ${_wordPara('Petugas 2 (Checker / PLP)', size: 16, align: 'center')}
          ${_wordPara('Otorisator Kunci Fisik', size: 15, color: '475569', align: 'center')}
          ${_wordPara('', size: 36)}
          ${_wordPara('( Pranata Lab Pendidikan / PLP )', bold: true, size: 16, align: 'center')}
          ${_wordPara('ID: CHECKER01', size: 15, color: '64748B', align: 'center')}
        </w:tc>
        <w:tc><w:tcPr><w:tcW w:w="33" w:type="pct"/></w:tcPr>
          ${_wordPara('Mengetahui:', bold: true, size: 16, color: '1E3A8A', align: 'center')}
          ${_wordPara('Ketua Jurusan Teknologi Informasi &amp; Komputer', size: 15, color: '475569', align: 'center')}
          ${_wordPara('', size: 36)}
          ${_wordPara('Salahuddin, S.T., M.Cs.', bold: true, size: 16, align: 'center')}
          ${_wordPara('NIP: 197404242002121001', size: 15, color: '64748B', align: 'center')}
        </w:tc>
      </w:tr>
    </w:tbl>

    <w:sectPr>
      <w:pgSz w:w="16838" w:h="11906" w:orient="landscape"/>
      <w:pgMar w:top="720" w:right="720" w:bottom="720" w:left="720"/>
    </w:sectPr>
  </w:body>
</w:wordDocument>''';
  }

  // ─── Helpers ────────────────────────────────────────────────────────────────

  static String _wordPara(
    String text, {
    bool bold = false,
    int size = 18,
    String color = '0F172A',
    String align = 'left',
  }) {
    final b = bold ? '<w:b/>' : '';
    return '''<w:p>
      <w:pPr><w:jc w:val="$align"/></w:pPr>
      <w:r>
        <w:rPr>$b<w:color w:val="$color"/><w:sz w:val="$size"/><w:sz-cs w:val="$size"/></w:rPr>
        <w:t xml:space="preserve">${_escXml(text)}</w:t>
      </w:r>
    </w:p>''';
  }

  static String _wordHRule() => '''<w:p>
    <w:pPr><w:pBdr><w:bottom w:val="single" w:sz="6" w:color="1E3A8A"/></w:pBdr></w:pPr>
  </w:p>''';

  static String _wordHeaderCell(String text) => '''<w:tc>
    <w:tcPr>
      <w:shd w:val="clear" w:color="auto" w:fill="1E3A8A"/>
      <w:tcMar><w:top w:w="80" w:type="dxa"/><w:left w:w="80" w:type="dxa"/><w:bottom w:w="80" w:type="dxa"/><w:right w:w="80" w:type="dxa"/></w:tcMar>
    </w:tcPr>
    <w:p>
      <w:pPr><w:jc w:val="center"/></w:pPr>
      <w:r>
        <w:rPr><w:b/><w:color w:val="FFFFFF"/><w:sz w:val="14"/><w:sz-cs w:val="14"/></w:rPr>
        <w:t xml:space="preserve">${_escXml(text)}</w:t>
      </w:r>
    </w:p>
  </w:tc>''';

  static String _wordRow(List<String> cells, {String rowBg = 'FFFFFF'}) {
    final cellsXml = cells.map((c) => '''<w:tc>
      <w:tcPr>
        <w:shd w:val="clear" w:color="auto" w:fill="$rowBg"/>
        <w:tcMar><w:top w:w="60" w:type="dxa"/><w:left w:w="80" w:type="dxa"/><w:bottom w:w="60" w:type="dxa"/><w:right w:w="80" w:type="dxa"/></w:tcMar>
      </w:tcPr>
      <w:p>
        <w:r>
          <w:rPr><w:sz w:val="14"/><w:sz-cs w:val="14"/></w:rPr>
          <w:t xml:space="preserve">${_escXml(c)}</w:t>
        </w:r>
      </w:p>
    </w:tc>''').join('\n');
    return '<w:tr>$cellsXml</w:tr>';
  }

  static String _escXml(String text) => text
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;')
      .replaceAll("'", '&apos;');

  static String _dd(int n) => n.toString().padLeft(2, '0');
}
