import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class StudentMakerCheckerStepper extends StatelessWidget {
  final Map<String, dynamic> loan;

  const StudentMakerCheckerStepper({super.key, required this.loan});

  @override
  Widget build(BuildContext context) {
    final status = loan['current_status']?.toString() ?? '';

    // Step configuration based on current loan status
    final isPendingMaker = status == 'PENDING_MAKER';
    final isPendingChecker = status == 'PENDING_CHECKER';
    final isCheckerApproved = status == 'CHECKER_APPROVED';
    final isActiveInUse = status == 'ACTIVE_IN_USE';
    final isCompleted = status == 'COMPLETED';

    final steps = [
      {
        'title': 'Pengajuan Online',
        'sub': 'Oleh Mahasiswa',
        'done': true,
        'current': isPendingMaker,
      },
      {
        'title': 'Verifikasi Maker',
        'sub': 'Petugas 1 (Berkas)',
        'done': isPendingChecker || isCheckerApproved || isActiveInUse || isCompleted,
        'current': isPendingChecker,
      },
      {
        'title': 'Otorisasi Checker',
        'sub': 'Petugas 2 (Fisik)',
        'done': isCheckerApproved || isActiveInUse || isCompleted,
        'current': isCheckerApproved,
      },
      {
        'title': 'Kunci Digunakan',
        'sub': 'Aktif di Laboratorium',
        'done': isActiveInUse || isCompleted,
        'current': isActiveInUse,
      },
      {
        'title': 'Pengembalian Selesai',
        'sub': 'Audit Locked',
        'done': isCompleted,
        'current': isCompleted,
      },
    ];

    return Row(
      children: List.generate(steps.length, (idx) {
        final s = steps[idx];
        final bool isDone = s['done'] == true;
        final bool isCurrent = s['current'] == true;

        return Expanded(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: isCurrent
                            ? AppTheme.primaryBlue
                            : isDone
                                ? AppTheme.success
                                : const Color(0xFFF1F5F9),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isCurrent
                              ? AppTheme.primaryBlue
                              : isDone
                                  ? AppTheme.success
                                  : AppTheme.borderLight,
                          width: 1.5,
                        ),
                      ),
                      child: Center(
                        child: isDone && !isCurrent
                            ? const Icon(Icons.check_rounded,
                                color: Colors.white, size: 16)
                            : Text(
                                '${idx + 1}',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: isCurrent
                                      ? Colors.white
                                      : AppTheme.textMuted,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      s['title'] as String,
                      textAlign: TextAlign.center,
                      style: AppTheme.label(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: isCurrent
                            ? AppTheme.primaryBlue
                            : AppTheme.textPrimary,
                      ),
                    ),
                    Text(
                      s['sub'] as String,
                      textAlign: TextAlign.center,
                      style: AppTheme.label(
                          fontSize: 9.5, color: AppTheme.textMuted),
                    ),
                  ],
                ),
              ),
              if (idx < steps.length - 1)
                Container(
                  width: 24,
                  height: 2,
                  color: isDone ? AppTheme.success : AppTheme.borderLight,
                  margin: const EdgeInsets.only(bottom: 24),
                ),
            ],
          ),
        );
      }),
    );
  }
}
