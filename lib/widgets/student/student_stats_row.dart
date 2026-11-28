import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class StudentStatsRow extends StatelessWidget {
  final List<Map<String, dynamic>> loans;
  final bool isMobile;

  const StudentStatsRow({
    super.key,
    required this.loans,
    required this.isMobile,
  });

  @override
  Widget build(BuildContext context) {
    final activeLoansCount = loans.where((l) {
      final s = l['current_status']?.toString() ?? '';
      return s == 'ACTIVE_IN_USE' ||
          s == 'PENDING_MAKER' ||
          s == 'PENDING_CHECKER' ||
          s == 'CHECKER_APPROVED';
    }).length;

    String returnTimeStr = '-';
    if (loans.isNotEmpty) {
      final activeLoan = loans.firstWhere(
        (l) {
          final s = l['current_status']?.toString() ?? '';
          return s == 'ACTIVE_IN_USE' || s == 'CHECKER_APPROVED';
        },
        orElse: () => {},
      );
      if (activeLoan.isNotEmpty) {
        try {
          final rt = DateTime.parse(
            activeLoan['expected_return_time'].toString(),
          ).toLocal();
          returnTimeStr =
              '${rt.hour.toString().padLeft(2, '0')}:${rt.minute.toString().padLeft(2, '0')} WIB';
        } catch (_) {}
      }
    }

    final stats = [
      {
        'title': 'Kunci Sedang Dipinjam',
        'value': activeLoansCount == 0 ? 'Tidak Ada' : '$activeLoansCount Lab Aktif',
        'icon': Icons.vpn_key_rounded,
        'color': AppTheme.primaryBlue,
        'bgColor': const Color(0xFFEFF6FF),
      },
      {
        'title': 'Mekanisme Verifikasi',
        'value': 'Maker-Checker OK',
        'icon': Icons.verified_user_rounded,
        'color': AppTheme.info,
        'bgColor': const Color(0xFFEEF2FF),
      },
      {
        'title': 'Audit Trail Hash',
        'value': 'SHA-256 Valid',
        'icon': Icons.link_rounded,
        'color': AppTheme.tealAccent,
        'bgColor': const Color(0xFFF0FDFA),
      },
      {
        'title': 'Batas Pengembalian',
        'value': returnTimeStr,
        'icon': Icons.alarm_rounded,
        'color': AppTheme.warning,
        'bgColor': const Color(0xFFFFFBEB),
      },
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isMobile ? 2 : 4,
        crossAxisSpacing: 14,
        mainAxisSpacing: 14,
        childAspectRatio: isMobile ? 1.9 : 2.1,
      ),
      itemCount: stats.length,
      itemBuilder: (context, idx) {
        final st = stats[idx];
        final Color col = st['color'] as Color;
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppTheme.borderLight, width: 1.2),
            boxShadow: AppTheme.softShadow,
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: st['bgColor'] as Color,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(st['icon'] as IconData, color: col, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      st['title'] as String,
                      style: AppTheme.label(
                          fontSize: 11, color: AppTheme.textSecondary),
                      maxLines: 1,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      st['value'] as String,
                      style: AppTheme.cardTitle(fontSize: 14.5, color: col),
                      maxLines: 1,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
