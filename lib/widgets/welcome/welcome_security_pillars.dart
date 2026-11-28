import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../animated_widgets.dart';
import '../security_card.dart';

class WelcomeSecurityPillars extends StatelessWidget {
  final bool isMobile;

  const WelcomeSecurityPillars({super.key, required this.isMobile});

  @override
  Widget build(BuildContext context) {
    final pillars = [
      const SecurityCard(
        icon: Icons.verified_user_rounded,
        title: 'Maker-Checker Dual Control',
        badgeText: 'Four-Eyes Rule',
        accentColor: AppTheme.primaryBlue,
        iconBgColor: Color(0xFFEFF6FF),
        description:
            'Petugas 1 (Maker) memeriksa identitas dan berkas fisik, Petugas 2 (Checker) memberikan otorisasi rilis kunci via token verifikasi terenkripsi.',
      ),
      const SecurityCard(
        icon: Icons.link_rounded,
        title: 'Tamper-Evident Audit Trail',
        badgeText: 'SHA-256 Ledger',
        accentColor: AppTheme.tealAccent,
        iconBgColor: Color(0xFFF0FDFA),
        description:
            'Setiap mutasi peminjaman dan pengembalian dirangkai dalam rantai blok hash kriptografis. Perubahan data sepihak akan langsung memicu alarm integritas.',
      ),
      const SecurityCard(
        icon: Icons.lock_outline_rounded,
        title: 'TLS 1.3 & Enkripsi DB',
        badgeText: 'AES-256-GCM',
        accentColor: AppTheme.info,
        iconBgColor: Color(0xFFEEF2FF),
        description:
            'Komunikasi web terlindungi enkripsi transit TLS 1.3, dan data privasi (NIM/NIP, kontak) terenkripsi at-rest menggunakan cipher AES-256 berotentikasi.',
      ),
      const SecurityCard(
        icon: Icons.vpn_key_rounded,
        title: 'Monitoring 40+ Lab & Ruangan',
        badgeText: 'Real-Time State',
        accentColor: AppTheme.success,
        iconBgColor: Color(0xFFECFDF5),
        description:
            'Transparansi penuh ketersediaan kunci laboratorium JTIK PNL secara langsung, lengkap dengan jadwal praktikum, timer peminjaman, dan penanggung jawab.',
      ),
    ];

    return FadeSlideIn(
      delay: const Duration(milliseconds: 200),
      beginOffset: const Offset(0, 0.06),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text('Pilar Keamanan & Keandalan Sistem',
              style: AppTheme.sectionTitle()),
          const SizedBox(height: 8),
          Text(
            'Dirancang khusus untuk tata kelola aset kritis Jurusan TIK Politeknik Negeri Lhokseumawe',
            style: AppTheme.body(fontSize: 14),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 28),
          isMobile
              ? Column(
                  children: pillars
                      .map((p) => Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: p,
                          ))
                      .toList(),
                )
              : GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 20,
                  mainAxisSpacing: 20,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  childAspectRatio: 1.7,
                  children: pillars,
                ),
        ],
      ),
    );
  }
}
