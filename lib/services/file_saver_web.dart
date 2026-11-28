// ignore: avoid_web_libraries_in_flutter, deprecated_member_use
import 'dart:html' as html;
import 'dart:convert';

/// Unduh file teks (CSV / XML / DOC) sebagai attachment.
void downloadFileWeb(String content, String filename) {
  // UTF-8 BOM untuk memastikan Microsoft Excel membaca aksen & karakter secara sempurna
  final bytes = utf8.encode('\uFEFF$content');
  final blob = html.Blob([bytes], 'text/csv;charset=utf-8');
  final url = html.Url.createObjectUrlFromBlob(blob);
  html.AnchorElement(href: url)
    ..setAttribute('download', filename)
    ..click();
  html.Url.revokeObjectUrl(url);
}

/// Unduh file teks dengan MIME type kustom (misal: application/msword untuk .doc).
void downloadRawTextWeb(String content, String filename, String mimeType) {
  final bytes = utf8.encode(content);
  final blob = html.Blob([bytes], mimeType);
  final url = html.Url.createObjectUrlFromBlob(blob);
  html.AnchorElement(href: url)
    ..setAttribute('download', filename)
    ..click();
  html.Url.revokeObjectUrl(url);
}

/// Buka HTML di tab baru. Browser akan menjalankan window.print()
/// (sudah ada di dalam HTML) → pengguna memilih "Save as PDF".
void openPrintWindowWeb(String htmlContent) {
  final bytes = utf8.encode(htmlContent);
  final blob = html.Blob([bytes], 'text/html;charset=utf-8');
  final url = html.Url.createObjectUrlFromBlob(blob);
  html.window.open(url, '_blank');
  // Revoke setelah delay singkat agar tab sempat memuat blob
  Future.delayed(const Duration(seconds: 5), () {
    html.Url.revokeObjectUrl(url);
  });
}
