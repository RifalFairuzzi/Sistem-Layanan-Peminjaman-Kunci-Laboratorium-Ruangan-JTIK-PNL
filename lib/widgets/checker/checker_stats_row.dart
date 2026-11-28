import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class CheckerStatsRow extends StatelessWidget {
  final int pendingReleaseCount;
  final int activeInUseCount;
  final int completedHistoryCount;
  final bool isMobile;

  const CheckerStatsRow({
    super.key,
    required this.pendingReleaseCount,
    required this.activeInUseCount,
    required this.completedHistoryCount,
    required this.isMobile,
  });

  @override
  Widget build(BuildContext context) {
    final stats = [
      {
        'title': 'Siap Otorisasi Rilis',
        'value': '$pendingReleaseCount Kunci',
        'sub': 'Sudah Di-ACC Maker',
        'icon': Icons.vpn_key_rounded,
        'color': AppTheme.primaryBlue,
      },
      {
        'title': 'Kunci Sedang Digunakan',
        'value': '$activeInUseCount Lab',
        'sub': 'Aktif di Gedung TIK',
        'icon': Icons.lock_clock_rounded,
        'color': const Color(0xFFD97706),
      },
      {
        'title': 'Selesai Dikembalikan',
        'value': '$completedHistoryCount Kunci',
        'sub': 'Audit Locked SHA-256',
        'icon': Icons.inventory_2_rounded,
        'color': AppTheme.success,
      },
      {
        'title': 'Total Kunci Terdaftar',
        'value': '41 Ruangan',
        'sub': 'RFID Tagged & Siap',
        'icon': Icons.key_rounded,
        'color': AppTheme.skyBlue,
      },
    ];

    return isMobile
        ? Column(
            children: stats
                .map(
                  (s) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _buildStatItem(s),
                  ),
                )
                .toList(),
          )
        : Row(
            children: stats
                .map(
                  (s) => Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      child: _buildStatItem(s),
                    ),
                  ),
                )
                .toList(),
          );
  }

  Widget _buildStatItem(Map<String, dynamic> s) {
    return Container(
      padding: const EdgeInsets.all(16),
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
              Text(
                s['title'] as String,
                style: AppTheme.label(
                    fontSize: 11.5, color: AppTheme.textSecondary),
              ),
              Icon(s['icon'] as IconData, size: 18, color: s['color'] as Color),
            ],
          ),
          const SizedBox(height: 8),
          Text(s['value'] as String, style: AppTheme.cardTitle(fontSize: 18)),
          const SizedBox(height: 3),
          Text(
            s['sub'] as String,
            style: AppTheme.label(fontSize: 10.5, color: AppTheme.textMuted),
          ),
        ],
      ),
    );
  }
}
