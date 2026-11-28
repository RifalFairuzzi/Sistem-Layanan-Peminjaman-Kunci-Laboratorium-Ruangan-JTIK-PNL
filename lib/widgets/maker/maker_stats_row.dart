import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class MakerStatsRow extends StatelessWidget {
  final int incomingLoansCount;
  final int pendingUsersCount;
  final int verifiedUsersCount;
  final bool isMobile;

  const MakerStatsRow({
    super.key,
    required this.incomingLoansCount,
    required this.pendingUsersCount,
    required this.verifiedUsersCount,
    required this.isMobile,
  });

  @override
  Widget build(BuildContext context) {
    final stats = [
      {
        'title': 'Pengajuan Kunci',
        'value': '$incomingLoansCount Berkas',
        'sub': 'Antrean di Meja Loket',
        'icon': Icons.pending_actions_rounded,
        'color': const Color(0xFFD97706),
      },
      {
        'title': 'Verifikasi Akun',
        'value': '$pendingUsersCount Akun Baru',
        'sub': 'Menunggu Validasi KTM',
        'icon': Icons.how_to_reg_rounded,
        'color': AppTheme.primaryBlue,
      },
      {
        'title': 'Akun Telah Diaktifkan',
        'value': '$verifiedUsersCount Orang',
        'sub': 'Akses Peminjaman Terbuka',
        'icon': Icons.verified_user_rounded,
        'color': AppTheme.success,
      },
      {
        'title': 'Roster Terkoneksi',
        'value': 'Gasal 26/27',
        'sub': '4 Prodi JTIK PNL',
        'icon': Icons.sync_rounded,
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
