import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class CheckerActiveCard extends StatelessWidget {
  final Map<String, dynamic> active;
  final int index;
  final bool isMobile;
  final Function(int index) onConfirmReturn;

  const CheckerActiveCard({
    super.key,
    required this.active,
    required this.index,
    required this.isMobile,
    required this.onConfirmReturn,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFDE68A), width: 1.3),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const Icon(Icons.vpn_key_rounded,
                  color: Color(0xFFD97706), size: 22),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${active['room_code']} - ${active['room_name']}',
                      style: AppTheme.cardTitle(fontSize: 14)),
                  Text(
                    'Peminjam: ${active['student_name']} (NIM: ${active['nim']}) • Dirilis: ${active['released_at']}',
                    style: AppTheme.label(
                        fontSize: 11.5, color: AppTheme.textSecondary),
                  ),
                ],
              ),
            ],
          ),
          ElevatedButton.icon(
            onPressed: () => onConfirmReturn(index),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.success,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              elevation: 0,
            ),
            icon: const Icon(Icons.inventory_2_rounded, size: 16),
            label: const Text(
              'Konfirmasi Pengembalian',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11.5),
            ),
          ),
        ],
      ),
    );
  }
}

class CheckerEmptyReleaseState extends StatelessWidget {
  const CheckerEmptyReleaseState({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Center(
        child: Column(
          children: [
            const Icon(Icons.vpn_key_off_rounded,
                size: 40, color: AppTheme.textMuted),
            const SizedBox(height: 10),
            Text(
              'Tidak Ada Kunci yang Menunggu Otorisasi Checker',
              style: AppTheme.cardTitle(fontSize: 14.5),
            ),
            const SizedBox(height: 4),
            Text(
              'Semua kunci yang lolos verifikasi Petugas Loket (Maker) telah diserahkan.',
              style: AppTheme.body(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class CheckerEmptyActiveState extends StatelessWidget {
  const CheckerEmptyActiveState({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Center(
        child: Text(
          'Semua kunci laboratorium telah berada rapi di lemari penyimpanan.',
          style: AppTheme.body(fontSize: 12.5),
        ),
      ),
    );
  }
}
