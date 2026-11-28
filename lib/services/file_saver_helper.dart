import 'package:flutter/foundation.dart';
import 'file_saver_web.dart' if (dart.library.io) 'file_saver_stub.dart';

class FileSaverHelper {
  /// Unduh CSV / Excel dengan UTF-8 BOM (agar Excel Windows membaca karakter dengan benar).
  static void downloadCsv({
    required String csvContent,
    required String filename,
  }) {
    if (kIsWeb) {
      downloadFileWeb(csvContent, filename);
    }
  }

  /// Unduh dokumen Word (.doc) dengan MIME type application/msword.
  static void downloadWord({
    required String xmlContent,
    required String filename,
  }) {
    if (kIsWeb) {
      downloadRawTextWeb(xmlContent, filename, 'application/msword');
    }
  }

  /// Buka laporan HTML di tab baru lalu trigger window.print()
  /// untuk ekspor PDF via dialog cetak browser (Landscape → Save as PDF).
  static void openPdfPrint({required String htmlContent}) {
    if (kIsWeb) {
      openPrintWindowWeb(htmlContent);
    }
  }
}
