import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../animated_widgets.dart';
import 'hover_animated_button.dart';

class WelcomeHeroSection extends StatelessWidget {
  final bool isMobile;
  final Animation<double> badgeFade;
  final Animation<Offset> badgeSlide;
  final Animation<double> heroFade;
  final Animation<Offset> heroSlide;
  final Animation<double> subFade;
  final Animation<double> buttonFade;
  final Animation<Offset> buttonSlide;
  final VoidCallback onLoginTap;
  final VoidCallback onRegisterTap;
  final VoidCallback onRosterTap;

  const WelcomeHeroSection({
    super.key,
    required this.isMobile,
    required this.badgeFade,
    required this.badgeSlide,
    required this.heroFade,
    required this.heroSlide,
    required this.subFade,
    required this.buttonFade,
    required this.buttonSlide,
    required this.onLoginTap,
    required this.onRegisterTap,
    required this.onRosterTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const SizedBox(height: 18),
        _buildPnlBadge(),
        const SizedBox(height: 20),
        _buildHeroTitles(),
        const SizedBox(height: 14),
        _buildSubtitle(),
        const SizedBox(height: 10),
        _buildFeatureChips(),
        const SizedBox(height: 28),
        _buildButtons(),
      ],
    );
  }

  Widget _buildPnlBadge() {
    return FadeTransition(
      opacity: badgeFade,
      child: SlideTransition(
        position: badgeSlide,
        child: FloatWidget(
          amplitude: 4,
          duration: const Duration(milliseconds: 2800),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: const Color(0xFFDBEAFE), width: 1.4),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primaryBlue.withValues(alpha: 0.08),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: AppTheme.primaryBlue,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.account_balance_rounded,
                    color: Colors.white,
                    size: 13,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  'POLITEKNIK NEGERI LHOKSEUMAWE • JURUSAN TIK',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                    color: AppTheme.primaryBlue,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeroTitles() {
    return Column(
      children: [
        // "SELAMAT DATANG" spinning gradient badge
        FadeTransition(
          opacity: badgeFade,
          child: SpinningGradientBadge(text: '✨  SELAMAT DATANG'),
        ),
        const SizedBox(height: 18),
        // Main big title: shimmer on key word + fade-slide
        FadeTransition(
          opacity: heroFade,
          child: SlideTransition(
            position: heroSlide,
            child: Column(
              children: [
                ShimmerText(
                  text: 'Sistem Layanan Peminjaman Kunci',
                  textAlign: TextAlign.center,
                  style: AppTheme.heroTitle(
                    fontSize: isMobile ? 26 : 44,
                  ),
                  shimmerColors: const [
                    Color(0xFF0F172A),
                    Color(0xFF1E40AF),
                    Color(0xFF0EA5E9),
                    Color(0xFF0F172A),
                  ],
                ),
                Text(
                  'Laboratorium & Ruangan',
                  textAlign: TextAlign.center,
                  style: AppTheme.heroTitle(
                    fontSize: isMobile ? 26 : 44,
                    color: AppTheme.primaryBlue,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSubtitle() {
    return FadeTransition(
      opacity: subFade,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 780),
        child: Text(
          'Platform tata kelola kunci laboratorium JTIK terintegrasi dengan verifikasi ganda Maker-Checker, audit trail anti-manipulasi kriptografis SHA-256, pengamanan transmisi TLS 1.3, serta enkripsi basis data AES-256-GCM.',
          textAlign: TextAlign.center,
          style: AppTheme.body(fontSize: 15.5),
        ),
      ),
    );
  }

  Widget _buildFeatureChips() {
    return FadeTransition(
      opacity: subFade,
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 10,
        runSpacing: 8,
        children: [
          AnimatedFeatureChip(
            icon: Icons.verified_user_rounded,
            label: 'Maker-Checker',
            color: AppTheme.primaryBlue,
            bgColor: const Color(0xFFEFF6FF),
            delay: const Duration(milliseconds: 700),
          ),
          AnimatedFeatureChip(
            icon: Icons.link_rounded,
            label: 'SHA-256 Hash Ledger',
            color: AppTheme.tealAccent,
            bgColor: const Color(0xFFF0FDFA),
            delay: const Duration(milliseconds: 850),
          ),
          AnimatedFeatureChip(
            icon: Icons.lock_outline_rounded,
            label: 'AES-256-GCM',
            color: AppTheme.info,
            bgColor: const Color(0xFFEEF2FF),
            delay: const Duration(milliseconds: 1000),
          ),
          AnimatedFeatureChip(
            icon: Icons.https_rounded,
            label: 'TLS 1.3',
            color: AppTheme.success,
            bgColor: AppTheme.successLight,
            delay: const Duration(milliseconds: 1150),
          ),
        ],
      ),
    );
  }

  Widget _buildButtons() {
    return FadeTransition(
      opacity: buttonFade,
      child: SlideTransition(
        position: buttonSlide,
        child: Wrap(
          alignment: WrapAlignment.center,
          spacing: 16,
          runSpacing: 12,
          children: [
            HoverAnimatedButton(
              onTap: onLoginTap,
              isPrimary: true,
              label: 'Masuk ke Sistem (Login)',
              icon: Icons.login_rounded,
            ),
            HoverAnimatedButton(
              onTap: onRegisterTap,
              isPrimary: false,
              label: 'Daftar Akun Baru',
              icon: Icons.app_registration_rounded,
            ),
            OutlinedButton.icon(
              onPressed: onRosterTap,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.primaryBlue,
                backgroundColor: const Color(0xFFEFF6FF),
                side: const BorderSide(color: Color(0xFFBFDBFE), width: 1.2),
                padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              icon: const Icon(Icons.calendar_month_rounded, size: 18),
              label: Text(
                'Roster Digital & Ketersediaan Lab',
                style: AppTheme.label(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.primaryBlue,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
