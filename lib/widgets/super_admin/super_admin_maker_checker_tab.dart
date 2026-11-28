import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class SuperAdminMakerCheckerTab extends StatelessWidget {
  final bool isMobile;

  const SuperAdminMakerCheckerTab({super.key, required this.isMobile});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 18 : 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppTheme.borderLight),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Pusat Pengawasan Maker-Checker (Four-Eyes Rule)',
                    style: AppTheme.sectionTitle(fontSize: 17),
                  ),
                  Text(
                    'Verifikasi berjenjang Petugas 1 (Maker/Berkas) & Petugas 2 (Checker/Kunci Fisik).',
                    style: AppTheme.body(fontSize: 12.5),
                  ),
                ],
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFBFDBFE)),
                ),
                child: const Text(
                  'Kajur Executive Authority',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primaryBlue,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Divider(height: 1, color: AppTheme.borderLight),
          const SizedBox(height: 20),

          // Peminjaman Aktif yang diawasi
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.assignment_turned_in_rounded,
                            color: AppTheme.success, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'Kode Permintaan: LOAN-PNL-20261128-001',
                          style: AppTheme.cardTitle(fontSize: 14),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppTheme.successLight,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'ACTIVE_IN_USE',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF166534),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Ruangan: TIK.204 - Lab Rekayasa Perangkat Lunak',
                  style: AppTheme.label(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
                Text(
                  'Peminjam: rival (NIM: 2022903430028 • TRKJ)',
                  style: AppTheme.label(
                      fontSize: 12, color: AppTheme.textSecondary),
                ),
                Text(
                  'Tujuan: Praktikum Mandiri Mahasiswa & Pengembangan Skripsi RPL',
                  style: AppTheme.label(
                      fontSize: 12, color: AppTheme.textSecondary),
                ),
                const SizedBox(height: 14),

                // Maker & Checker badges
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppTheme.borderLight),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.check_circle_rounded,
                                color: AppTheme.success, size: 16),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Maker: Petugas 1 (Terverifikasi)',
                                style: AppTheme.label(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppTheme.borderLight),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.check_circle_rounded,
                                color: AppTheme.success, size: 16),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Checker: Petugas 2 (Disahkan)',
                                style: AppTheme.label(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Executive Override Button
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            backgroundColor: AppTheme.primaryBlue,
                            content: Text(
                              'Executive Override: Status peminjaman berhasil divalidasi oleh Ketua Jurusan.',
                            ),
                          ),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppTheme.primaryBlue),
                        foregroundColor: AppTheme.primaryBlue,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                      ),
                      icon: const Icon(Icons.admin_panel_settings_rounded,
                          size: 16),
                      label: const Text(
                        'Otorisasi Darurat Kajur (Override)',
                        style: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
