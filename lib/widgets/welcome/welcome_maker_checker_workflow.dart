import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../animated_widgets.dart';

class WelcomeMakerCheckerWorkflow extends StatelessWidget {
  final bool isMobile;

  const WelcomeMakerCheckerWorkflow({super.key, required this.isMobile});

  @override
  Widget build(BuildContext context) {
    final steps = [
      {
        'num': '01',
        'title': 'Pengajuan Online',
        'desc':
            'Peminjam (Mahasiswa/Dosen) memilih lab & mengajukan permohonan peminjaman.',
        'tag': 'Peminjam',
        'color': AppTheme.primaryBlue,
      },
      {
        'num': '02',
        'title': 'Verifikasi Maker',
        'desc':
            'Petugas 1 memeriksa kelengkapan berkas fisik & merekomendasikan verifikasi.',
        'tag': 'Petugas Maker',
        'color': AppTheme.warning,
      },
      {
        'num': '03',
        'title': 'Otorisasi Checker',
        'desc':
            'Petugas 2 memeriksa KTM pemohon & mengesahkan penyerahan kunci fisik.',
        'tag': 'Petugas Checker',
        'color': AppTheme.info,
      },
      {
        'num': '04',
        'title': 'Pencatatan Rantai Hash',
        'desc':
            'Transaksi resmi tercatat permanen di Tamper-Evident Ledger SHA-256.',
        'tag': 'Audit Ledger',
        'color': AppTheme.success,
      },
    ];

    return FadeSlideIn(
      delay: const Duration(milliseconds: 400),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(isMobile ? 22 : 36),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: AppTheme.borderLight, width: 1.2),
          boxShadow: AppTheme.cardShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Alur Prosedur Verifikasi Dua Petugas (Maker-Checker)',
                        style: AppTheme.sectionTitle(fontSize: 18),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Menjamin integritas dan mencegah pengeluaran kunci tanpa persetujuan berjenjang',
                        style: AppTheme.body(fontSize: 13),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFBFDBFE)),
                  ),
                  child: Text(
                    'SOP Standar JTIK',
                    style: AppTheme.label(
                      color: AppTheme.primaryBlue,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            const Divider(height: 1, color: AppTheme.borderLight),
            const SizedBox(height: 28),
            isMobile
                ? Column(children: steps.map((s) => _buildStepItem(s)).toList())
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: steps
                        .map(
                          (s) => Expanded(
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 8),
                              child: _buildStepItem(s),
                            ),
                          ),
                        )
                        .toList(),
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepItem(Map<String, dynamic> s) {
    final color = s['color'] as Color;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceMuted,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                s['num'] as String,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: color,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: color.withValues(alpha: 0.3)),
                ),
                child: Text(
                  s['tag'] as String,
                  style: AppTheme.label(
                    fontSize: 10.5,
                    color: color,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(s['title'] as String, style: AppTheme.cardTitle()),
          const SizedBox(height: 6),
          Text(
            s['desc'] as String,
            style: AppTheme.body(fontSize: 12, height: 1.5),
          ),
        ],
      ),
    );
  }
}
