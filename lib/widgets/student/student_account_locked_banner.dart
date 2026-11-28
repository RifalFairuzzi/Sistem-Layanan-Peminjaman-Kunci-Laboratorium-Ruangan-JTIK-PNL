import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../models/user_profile.dart';

class StudentAccountLockedDialog {
  static void show(BuildContext context, UserProfile user) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF3C7),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.lock_rounded,
                  color: Color(0xFFB45309), size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Fitur Peminjaman Terkunci',
                      style: AppTheme.cardTitle(fontSize: 16)),
                  Text('Two-Tier Identity Gatekeeping',
                      style: AppTheme.label(
                          fontSize: 11, color: AppTheme.textSecondary)),
                ],
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Akun Anda (NIM/NIP: ${user.nimNip}) belum disetujui oleh Petugas Maker (Loket JTIK).',
              style: AppTheme.body(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            const Text(
              'Langkah untuk membuka kunci seluruh fitur peminjaman:\n'
              '1. Kunjungi Loket Pelayanan Kunci di Gedung JTIK Lt. 1.\n'
              '2. Tunjukkan Kartu Tanda Mahasiswa (KTM) atau Kartu Pegawai asli kepada Petugas 1 (Maker).\n'
              '3. Petugas Maker akan memvalidasi data Anda dan menyetujui akun secara realtime.\n'
              '4. Setelah disetujui, seluruh tombol peminjaman akan otomatis terbuka.',
              style: TextStyle(
                  fontSize: 12, height: 1.5, color: AppTheme.textSecondary),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryBlue,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Saya Mengerti'),
          ),
        ],
      ),
    );
  }
}

class StudentAccountLockedBanner extends StatelessWidget {
  final UserProfile user;
  final VoidCallback onShowGuide;

  const StudentAccountLockedBanner({
    super.key,
    required this.user,
    required this.onShowGuide,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFFDE68A), width: 1.5),
        boxShadow: AppTheme.softShadow,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFFEF3C7),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.lock_rounded,
                color: Color(0xFFB45309), size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Status Akun: Menunggu Verifikasi Petugas Maker',
                      style: AppTheme.cardTitle(
                          fontSize: 15.5, color: const Color(0xFF92400E)),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEE2E2),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'FITUR TERKUNCI',
                        style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFFB91C1C)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Halo ${user.fullName}, akun Anda berhasil dibuat namun belum disahkan oleh Petugas Loket (Maker). '
                  'Untuk mencegah penyalahgunaan aset laboratorium, seluruh fitur peminjaman dinonaktifkan sementara. '
                  'Silakan bawa Kartu Tanda Mahasiswa (KTM) atau Kartu Pegawai asli ke Loket Pelayanan Jurusan TIK PNL untuk mengaktifkan akun Anda.',
                  style: AppTheme.body(
                      fontSize: 12.5, color: const Color(0xFF78350F)),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: onShowGuide,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD97706),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 9),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                    elevation: 0,
                  ),
                  icon: const Icon(Icons.info_outline_rounded, size: 16),
                  label: const Text(
                    'Petunjuk Verifikasi di Loket Maker',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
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
