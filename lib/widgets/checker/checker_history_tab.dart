import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import 'checker_active_card.dart';

class CheckerHistoryTab extends StatelessWidget {
  final List<Map<String, dynamic>> activeInUse;
  final List<Map<String, dynamic>> completedHistory;
  final bool isMobile;
  final VoidCallback onExportPdf;
  final Function(int index) onConfirmReturn;

  const CheckerHistoryTab({
    super.key,
    required this.activeInUse,
    required this.completedHistory,
    required this.isMobile,
    required this.onExportPdf,
    required this.onConfirmReturn,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Action Bar Laporan PDF Resmi
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFFCA5A5), width: 1.3),
            boxShadow: AppTheme.cardShadow,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF2F2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.picture_as_pdf_rounded,
                        color: Color(0xFFB91C1C), size: 24),
                  ),
                  const SizedBox(width: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Laporan Rekapitulasi Peminjaman & Pengembalian Kunci',
                        style: AppTheme.cardTitle(fontSize: 15),
                      ),
                      Text(
                        'KOP Resmi JTIK PNL · Logo PNL · Lembar Pengesahan 3 Pihak · SHA-256 Audit.',
                        style: AppTheme.body(fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
              ElevatedButton.icon(
                onPressed: onExportPdf,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFB91C1C),
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  elevation: 2,
                ),
                icon: const Icon(Icons.print_rounded, size: 18),
                label: const Text(
                  'Cetak Laporan PDF',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 26),

        // Sub-Section A: Kunci Aktif yang Belum Dikembalikan
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Kunci Sedang Aktif di Laboratorium (${activeInUse.length})',
                  style: AppTheme.sectionTitle(fontSize: 17),
                ),
                Text(
                  'Klik "Konfirmasi Pengembalian" saat mahasiswa mengembalikan fisik kunci ke lemari.',
                  style: AppTheme.body(fontSize: 12.5),
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF3C7),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'Realtime Live Tracking',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFFB45309),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        if (activeInUse.isEmpty)
          const CheckerEmptyActiveState()
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: activeInUse.length,
            separatorBuilder: (ctx, idx) => const SizedBox(height: 12),
            itemBuilder: (ctx, idx) => CheckerActiveCard(
              active: activeInUse[idx],
              index: idx,
              isMobile: isMobile,
              onConfirmReturn: onConfirmReturn,
            ),
          ),

        const SizedBox(height: 32),

        // Sub-Section B: Riwayat Selesai (Completed Log)
        Text(
          'Riwayat Peminjaman Selesai Dikembalikan (${completedHistory.length})',
          style: AppTheme.sectionTitle(fontSize: 17),
        ),
        Text(
          'Telah melalui verifikasi Maker & Checker serta terkunci di SHA-256 Ledger.',
          style: AppTheme.body(fontSize: 12.5),
        ),
        const SizedBox(height: 14),

        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: completedHistory.length,
          separatorBuilder: (ctx, idx) => const SizedBox(height: 12),
          itemBuilder: (ctx, idx) => _buildCompletedCard(
            completedHistory[idx],
            isMobile,
          ),
        ),
      ],
    );
  }

  Widget _buildCompletedCard(Map<String, dynamic> item, bool isMobile) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 14 : 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderLight),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.verified_rounded,
                      color: AppTheme.success, size: 20),
                  const SizedBox(width: 10),
                  Text('${item['room_code']} - ${item['room_name']}',
                      style: AppTheme.cardTitle(fontSize: 14)),
                ],
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppTheme.successLight,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'COMPLETED',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF166534),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Peminjam: ${item['student_name']} (NIM: ${item['nim']})',
                  style: AppTheme.label(
                      fontSize: 12, color: AppTheme.textPrimary),
                ),
              ),
              Text(
                'Durasi: ${item['duration']}',
                style: AppTheme.label(
                    fontSize: 11.5, color: AppTheme.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Waktu Pinjam: ${item['released_at']} • Kembali: ${item['actual_return']}',
            style: AppTheme.label(fontSize: 11.5, color: AppTheme.textMuted),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(Icons.link_rounded,
                    size: 14, color: AppTheme.primaryBlue),
                const SizedBox(width: 6),
                Text(
                  'SHA-256 Audit Hash: ',
                  style: AppTheme.label(
                      fontSize: 11, color: AppTheme.textSecondary),
                ),
                Expanded(
                  child: Text(
                    item['tamper_hash'] != null
                        ? '${item['tamper_hash'].substring(0, 24)}...'
                        : 'e3b0c442...',
                    style: AppTheme.mono(
                        fontSize: 11, color: AppTheme.primaryBlue),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
