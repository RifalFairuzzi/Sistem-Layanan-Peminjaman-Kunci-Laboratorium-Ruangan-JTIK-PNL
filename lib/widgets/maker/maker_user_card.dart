import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class MakerUserCard extends StatelessWidget {
  final Map<String, dynamic> user;
  final int index;
  final bool isMobile;
  final Function(int index) onApprove;
  final Function(int index) onReject;

  const MakerUserCard({
    super.key,
    required this.user,
    required this.index,
    required this.isMobile,
    required this.onApprove,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    final isDosen = user['user_type'] == 'Dosen';

    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFFDE68A), width: 1.3),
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
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: isDosen
                          ? const Color(0xFFEDE9FE)
                          : const Color(0xFFEFF6FF),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Icon(
                        isDosen
                            ? Icons.school_rounded
                            : Icons.person_outline_rounded,
                        color: isDosen
                            ? const Color(0xFF7C3AED)
                            : AppTheme.primaryBlue,
                        size: 22,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(user['student_name'] ?? '',
                              style: AppTheme.cardTitle(fontSize: 15)),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: isDosen
                                  ? const Color(0xFFEDE9FE)
                                  : const Color(0xFFEFF6FF),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              user['user_type'] ?? 'Mahasiswa',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: isDosen
                                    ? const Color(0xFF6D28D9)
                                    : AppTheme.primaryBlue,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'NIM / NIP: ${user['nim']} • ${user['prodi']}',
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
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(Icons.lock_outline_rounded,
                        size: 13, color: Color(0xFFB45309)),
                    SizedBox(width: 5),
                    Text(
                      'Dashboard Terkunci',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFB45309),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: AppTheme.borderLight),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Terdaftar: ${user['registered_at']} • Email: ${user['email']}',
                style: AppTheme.label(
                    fontSize: 11.5, color: AppTheme.textMuted),
              ),
              Row(
                children: [
                  OutlinedButton.icon(
                    onPressed: () => onReject(index),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppTheme.danger),
                      foregroundColor: AppTheme.danger,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 9),
                    ),
                    icon: const Icon(Icons.close_rounded, size: 15),
                    label: const Text('Tolak Akun',
                        style: TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 12)),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton.icon(
                    onPressed: () => onApprove(index),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.success,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 9),
                      elevation: 0,
                    ),
                    icon: const Icon(Icons.verified_rounded, size: 15),
                    label: const Text(
                      'Setujui & Buka Kunci Akun',
                      style: TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class MakerVerifiedUserCard extends StatelessWidget {
  final Map<String, dynamic> item;
  final bool isMobile;

  const MakerVerifiedUserCard({
    super.key,
    required this.item,
    required this.isMobile,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const Icon(Icons.check_circle_rounded,
                  color: AppTheme.success, size: 18),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${item['student_name']} (${item['nim']})',
                      style: AppTheme.cardTitle(fontSize: 13.5)),
                  Text(
                    '${item['prodi']} • Diverifikasi oleh: ${item['verified_by']} • ${item['verified_at']}',
                    style: AppTheme.label(
                        fontSize: 11, color: AppTheme.textSecondary),
                  ),
                ],
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: AppTheme.successLight,
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Text(
              'ACTIVE & VERIFIED',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: Color(0xFF166534),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class MakerEmptyUsersState extends StatelessWidget {
  const MakerEmptyUsersState({super.key});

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
            const Icon(Icons.how_to_reg_rounded,
                size: 40, color: AppTheme.success),
            const SizedBox(height: 10),
            Text('Semua Akun Pengguna Telah Terverifikasi!',
                style: AppTheme.cardTitle(fontSize: 14.5)),
            const SizedBox(height: 4),
            Text(
              'Tidak ada pendaftaran akun mahasiswa/dosen baru yang menunggu persetujuan Maker.',
              style: AppTheme.body(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class MakerEmptyLoanState extends StatelessWidget {
  const MakerEmptyLoanState({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Center(
        child: Column(
          children: [
            const Icon(Icons.done_all_rounded,
                size: 48, color: AppTheme.success),
            const SizedBox(height: 12),
            Text('Semua Berkas di Meja Loket Telah Selesai Diproses!',
                style: AppTheme.cardTitle()),
            const SizedBox(height: 6),
            Text(
              'Tidak ada pengajuan peminjaman baru yang menunggu verifikasi Petugas Maker saat ini.',
              style: AppTheme.body(fontSize: 12.5),
            ),
          ],
        ),
      ),
    );
  }
}
