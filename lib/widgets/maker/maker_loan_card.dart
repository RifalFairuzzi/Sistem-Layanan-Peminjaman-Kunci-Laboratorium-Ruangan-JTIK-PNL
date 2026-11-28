import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class MakerLoanCard extends StatelessWidget {
  final Map<String, dynamic> req;
  final int index;
  final bool isMobile;
  final Function(int index) onApprove;
  final Function(int index) onReject;

  const MakerLoanCard({
    super.key,
    required this.req,
    required this.index,
    required this.isMobile,
    required this.onApprove,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFBFDBFE), width: 1.2),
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
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.person_rounded,
                        color: AppTheme.primaryBlue, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(req['student_name'] ?? '',
                          style: AppTheme.cardTitle(fontSize: 15.5)),
                      Text(
                        'NIM: ${req['nim']} • ${req['prodi']}',
                        style: AppTheme.label(
                            fontSize: 12, color: AppTheme.textSecondary),
                      ),
                    ],
                  ),
                ],
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Menunggu Maker',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFB45309),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, color: AppTheme.borderLight),
          const SizedBox(height: 14),

          // Detail Ruangan & Keperluan
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Ruangan / Laboratorium:',
                        style: AppTheme.label(
                            fontSize: 11, color: AppTheme.textMuted)),
                    const SizedBox(height: 3),
                    Text(
                      '${req['room_code']} - ${req['room_name']}',
                      style: AppTheme.cardTitle(
                          fontSize: 13.5, color: AppTheme.primaryBlue),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Jadwal Permintaan:',
                        style: AppTheme.label(
                            fontSize: 11, color: AppTheme.textMuted)),
                    const SizedBox(height: 3),
                    Text(
                      req['duration'] ?? '',
                      style: AppTheme.label(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Keperluan: "${req['purpose']}"',
            style: AppTheme.body(fontSize: 12.5, color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 16),

          // Action Buttons: Approve / Reject
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              OutlinedButton.icon(
                onPressed: () => onReject(index),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppTheme.danger),
                  foregroundColor: AppTheme.danger,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                ),
                icon: const Icon(Icons.close_rounded, size: 16),
                label: const Text(
                  'Tolak Berkas',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
                ),
              ),
              const SizedBox(width: 10),
              ElevatedButton.icon(
                onPressed: () => onApprove(index),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.success,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  elevation: 0,
                ),
                icon: const Icon(Icons.check_rounded, size: 16),
                label: const Text(
                  'Loloskan ke Petugas 2 (Checker)',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
