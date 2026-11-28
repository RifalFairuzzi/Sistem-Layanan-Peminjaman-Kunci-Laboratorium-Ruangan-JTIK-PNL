import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class SuperAdminStatsRow extends StatelessWidget {
  final bool isMobile;

  const SuperAdminStatsRow({super.key, required this.isMobile});

  @override
  Widget build(BuildContext context) {
    final stats = [
      {
        'title': 'Total Fasilitas',
        'value': '40+ Ruang',
        'sub': 'Lab & Kelas Terdaftar',
        'icon': Icons.business_rounded,
        'color': AppTheme.primaryBlue,
      },
      {
        'title': 'Kunci Sedang Dipinjam',
        'value': '1 Lab',
        'sub': 'Lab RPL TIK.204',
        'icon': Icons.vpn_key_rounded,
        'color': const Color(0xFFD97706),
      },
      {
        'title': 'Audit Chain SHA-256',
        'value': '100% Valid',
        'sub': 'Rantai Blok Terkunci',
        'icon': Icons.link_rounded,
        'color': AppTheme.success,
      },
      {
        'title': 'Maker-Checker Gate',
        'value': 'Siap Otorisasi',
        'sub': 'Dual Control Active',
        'icon': Icons.verified_user_rounded,
        'color': AppTheme.skyBlue,
      },
    ];

    return isMobile
        ? Column(
            children: stats
                .map((s) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _buildStatCard(s),
                    ))
                .toList(),
          )
        : Row(
            children: stats
                .map((s) => Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: _buildStatCard(s),
                      ),
                    ))
                .toList(),
          );
  }

  Widget _buildStatCard(Map<String, dynamic> s) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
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
                    fontSize: 12, color: AppTheme.textSecondary),
              ),
              Icon(s['icon'] as IconData,
                  size: 20, color: s['color'] as Color),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            s['value'] as String,
            style: AppTheme.cardTitle(fontSize: 19, color: AppTheme.textPrimary),
          ),
          const SizedBox(height: 4),
          Text(
            s['sub'] as String,
            style: AppTheme.label(fontSize: 11, color: AppTheme.textMuted),
          ),
        ],
      ),
    );
  }
}
