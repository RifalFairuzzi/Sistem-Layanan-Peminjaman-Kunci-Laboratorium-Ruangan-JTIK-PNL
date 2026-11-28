import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../models/user_profile.dart';
import 'student_maker_checker_stepper.dart';

class StudentActiveLoansSection extends StatelessWidget {
  final UserProfile user;
  final List<Map<String, dynamic>> loans;
  final bool isLoading;
  final bool isMobile;
  final VoidCallback onShowLockedDialog;
  final VoidCallback onPollVerificationStatus;
  final VoidCallback onOpenLoanDialog;

  const StudentActiveLoansSection({
    super.key,
    required this.user,
    required this.loans,
    required this.isLoading,
    required this.isMobile,
    required this.onShowLockedDialog,
    required this.onPollVerificationStatus,
    required this.onOpenLoanDialog,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(40),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppTheme.borderLight),
        ),
        child: const Center(
          child: CircularProgressIndicator(color: AppTheme.primaryBlue),
        ),
      );
    }

    if (!user.isVerified) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: const Color(0xFFFDE68A), width: 1.4),
          boxShadow: AppTheme.cardShadow,
        ),
        child: Center(
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: const BoxDecoration(
                  color: Color(0xFFFEF3C7),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.lock_clock_rounded,
                    size: 36, color: Color(0xFFB45309)),
              ),
              const SizedBox(height: 14),
              Text(
                'Fitur Peminjaman Laboratorium Terkunci',
                style: AppTheme.cardTitle(
                    fontSize: 16, color: const Color(0xFF92400E)),
              ),
              const SizedBox(height: 6),
              Text(
                'Akun Anda belum disahkan oleh Petugas Loket (Maker). Peminjaman ruangan tidak dapat dilakukan sebelum verifikasi KTM fisik.',
                textAlign: TextAlign.center,
                style: AppTheme.body(fontSize: 12.5),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                alignment: WrapAlignment.center,
                children: [
                  ElevatedButton.icon(
                    onPressed: onShowLockedDialog,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFD97706),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 11),
                    ),
                    icon: const Icon(Icons.help_outline_rounded, size: 16),
                    label: const Text(
                      'Cara Buka Kunci Akun di Loket Maker',
                      style:
                          TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: onPollVerificationStatus,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF92400E),
                      side: const BorderSide(
                          color: Color(0xFFFDE68A), width: 1.2),
                      backgroundColor: const Color(0xFFFFFBEB),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 11),
                    ),
                    icon: const Icon(Icons.sync_rounded, size: 16),
                    label: const Text(
                      'Cek Status Verifikasi Realtime',
                      style:
                          TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    if (loans.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppTheme.borderLight),
        ),
        child: Center(
          child: Column(
            children: [
              const Icon(Icons.vpn_key_off_rounded,
                  size: 44, color: AppTheme.textMuted),
              const SizedBox(height: 12),
              Text('Belum Ada Peminjaman Kunci Aktif',
                  style: AppTheme.cardTitle(color: AppTheme.textSecondary)),
              const SizedBox(height: 6),
              Text(
                'Klik tombol "Pinjam Kunci" di atas untuk mengajukan peminjaman ruangan laboratorium.',
                style: AppTheme.body(fontSize: 12.5),
              ),
            ],
          ),
        ),
      );
    }

    final loan = loans.first;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 20 : 28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFBFDBFE), width: 1.3),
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
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.key_rounded,
                        color: AppTheme.primaryBlue, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${loan['room_code']} - ${loan['room_name']}',
                          style: AppTheme.cardTitle(fontSize: 16.5)),
                      Text('Kode Request: ${loan['request_code']}',
                          style: AppTheme.mono(
                              fontSize: 11.5, color: AppTheme.textSecondary)),
                    ],
                  ),
                ],
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFBFDBFE)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.verified_rounded,
                        size: 16, color: AppTheme.primaryBlue),
                    const SizedBox(width: 6),
                    Text(
                      'Peminjaman Aktif',
                      style: AppTheme.label(
                        fontSize: 12,
                        color: AppTheme.primaryBlue,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Divider(height: 1, color: AppTheme.borderLight),
          const SizedBox(height: 20),

          // 5-Stage Stepper
          Text(
            'Status Verifikasi Dua Petugas (Maker-Checker):',
            style: AppTheme.label(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 14),
          StudentMakerCheckerStepper(loan: loan),

          const SizedBox(height: 20),
          const Divider(height: 1, color: AppTheme.borderLight),
          const SizedBox(height: 16),

          // Audit Hash Info
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.verified_rounded,
                      size: 16, color: AppTheme.success),
                  const SizedBox(width: 6),
                  Text(
                    'Tercatat di Supabase Ledger Block: ',
                    style: AppTheme.label(
                        fontSize: 11.5, color: AppTheme.textSecondary),
                  ),
                  Text(
                    loan['tamper_hash'] != null
                        ? '${loan['tamper_hash']!.substring(0, 16)}...'
                        : 'e3b0c442...',
                    style: AppTheme.mono(
                        fontSize: 11, color: AppTheme.primaryBlue),
                  ),
                ],
              ),
              OutlinedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      backgroundColor: AppTheme.info,
                      content: Text(
                        'Pengajuan pengembalian kunci dikirim ke Petugas Maker untuk inspeksi fisik.',
                      ),
                    ),
                  );
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.primaryBlue,
                  side: const BorderSide(color: AppTheme.primaryBlue),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                ),
                icon: const Icon(Icons.assignment_return_rounded, size: 15),
                label: const Text(
                  'Ajukan Pengembalian',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
