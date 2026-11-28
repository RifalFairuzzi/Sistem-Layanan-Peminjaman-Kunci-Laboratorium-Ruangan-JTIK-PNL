import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../widgets/ambient_background.dart';
import '../widgets/dynamic_island.dart';
import '../widgets/security_card.dart';
import '../widgets/auth_dialogs.dart';
import '../widgets/animated_widgets.dart';
import '../widgets/roster_digital_widget.dart';
import '../models/roster_item.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with TickerProviderStateMixin {
  // ── Staggered entrance controllers ──
  late AnimationController _masterCtrl;
  late Animation<double> _badgeFade;
  late Animation<Offset> _badgeSlide;
  late Animation<double> _heroFade;
  late Animation<Offset> _heroSlide;
  late Animation<double> _subFade;
  late Animation<double> _buttonFade;
  late Animation<Offset> _buttonSlide;

  final ScrollController _scrollController = ScrollController();
  final GlobalKey _rosterSectionKey = GlobalKey();

  @override
  void initState() {
    super.initState();

    // Single master timeline — 1200ms total
    _masterCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    // Badge: 0–300ms
    _badgeFade = CurvedAnimation(
      parent: _masterCtrl,
      curve: const Interval(0.0, 0.3, curve: Curves.easeOut),
    );
    _badgeSlide = Tween<Offset>(begin: const Offset(0, -0.5), end: Offset.zero)
        .animate(CurvedAnimation(
      parent: _masterCtrl,
      curve: const Interval(0.0, 0.35, curve: Curves.easeOutBack),
    ));

    // Hero title: 150–600ms
    _heroFade = CurvedAnimation(
      parent: _masterCtrl,
      curve: const Interval(0.10, 0.60, curve: Curves.easeOut),
    );
    _heroSlide = Tween<Offset>(begin: const Offset(0, 0.12), end: Offset.zero)
        .animate(CurvedAnimation(
      parent: _masterCtrl,
      curve: const Interval(0.10, 0.65, curve: Curves.easeOutCubic),
    ));

    // Subtitle: 300–750ms
    _subFade = CurvedAnimation(
      parent: _masterCtrl,
      curve: const Interval(0.25, 0.75, curve: Curves.easeOut),
    );

    // Buttons: 500–1000ms, slides from below
    _buttonFade = CurvedAnimation(
      parent: _masterCtrl,
      curve: const Interval(0.42, 0.90, curve: Curves.easeOut),
    );
    _buttonSlide = Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero)
        .animate(CurvedAnimation(
      parent: _masterCtrl,
      curve: const Interval(0.42, 0.95, curve: Curves.easeOutBack),
    ));

    _masterCtrl.forward();
  }

  @override
  void dispose() {
    _masterCtrl.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToLabs() {
    _scrollToRoster();
  }

  void _scrollToRoster() {
    final ctx = _rosterSectionKey.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(ctx,
          duration: const Duration(milliseconds: 700),
          curve: Curves.easeInOutCubic);
    }
  }

  void _handleBorrowKeyFromRoster(RosterScheduleItem item) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppTheme.primaryBlue,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        content: Row(
          children: [
            const Icon(Icons.vpn_key_rounded, color: Colors.white, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Kunci Ruangan ${item.room} dipilih dari Roster. Silakan Masuk untuk verifikasi Maker-Checker.',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
    _openLogin();
  }

  void _openLogin() => AuthDialogs.showLoginDialog(
      context: context, onSwitchToRegister: _openRegister);
  void _openRegister() => AuthDialogs.showRegisterDialog(
      context: context, onSwitchToLogin: _openLogin);

  @override
  Widget build(BuildContext context) {
    final sw = MediaQuery.of(context).size.width;
    final isMobile = sw < 800;

    return Scaffold(
      body: AmbientBackground(
        child: Stack(
          children: [
            Positioned.fill(
              child: SingleChildScrollView(
                controller: _scrollController,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.only(top: 90, bottom: 60),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1140),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                          horizontal: isMobile ? 20 : 36),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const SizedBox(height: 18),
                          _buildBadge(),
                          const SizedBox(height: 20),
                          _buildHero(isMobile),
                          const SizedBox(height: 14),
                          _buildSubtitle(),
                          const SizedBox(height: 10),
                          _buildFeatureChips(),
                          const SizedBox(height: 28),
                          _buildButtons(isMobile),
                          const SizedBox(height: 56),
                          _buildSecurityPillarsSection(isMobile),
                          const SizedBox(height: 64),
                          _buildMakerCheckerWorkflow(isMobile),
                          const SizedBox(height: 64),
                          _buildRosterDigitalSection(isMobile),
                          const SizedBox(height: 70),
                          _buildFooter(),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            DynamicIslandWidget(
              onLoginTap: _openLogin,
              onRegisterTap: _openRegister,
              onExploreLabsTap: _scrollToLabs,
              onRosterTap: _scrollToRoster,
            ),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  //  SECTION BUILDERS
  // ─────────────────────────────────────────────

  Widget _buildBadge() {
    return FadeTransition(
      opacity: _badgeFade,
      child: SlideTransition(
        position: _badgeSlide,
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
                  child: const Icon(Icons.account_balance_rounded,
                      color: Colors.white, size: 13),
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

  Widget _buildHero(bool isMobile) {
    return Column(
      children: [
        // "SELAMAT DATANG" spinning gradient badge
        FadeTransition(
          opacity: _badgeFade,
          child: SpinningGradientBadge(text: '✨  SELAMAT DATANG'),
        ),

        const SizedBox(height: 18),

        // Main big title: shimmer on key word + fade-slide
        FadeTransition(
          opacity: _heroFade,
          child: SlideTransition(
            position: _heroSlide,
            child: Column(
              children: [
                // Line 1 — shimmer on "Sistem Layanan"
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
                // Line 2 — static solid bold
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
      opacity: _subFade,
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
      opacity: _subFade,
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

  Widget _buildButtons(bool isMobile) {
    return FadeTransition(
      opacity: _buttonFade,
      child: SlideTransition(
        position: _buttonSlide,
        child: Wrap(
          alignment: WrapAlignment.center,
          spacing: 16,
          runSpacing: 12,
          children: [
            _HoverAnimatedButton(
              onTap: _openLogin,
              isPrimary: true,
              label: 'Masuk ke Sistem (Login)',
              icon: Icons.login_rounded,
            ),
            _HoverAnimatedButton(
              onTap: _openRegister,
              isPrimary: false,
              label: 'Daftar Akun Baru',
              icon: Icons.app_registration_rounded,
            ),
            OutlinedButton.icon(
              onPressed: _scrollToRoster,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.primaryBlue,
                backgroundColor: const Color(0xFFEFF6FF),
                side: const BorderSide(color: Color(0xFFBFDBFE), width: 1.2),
                padding:
                    const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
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

  Widget _buildSecurityPillarsSection(bool isMobile) {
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

  Widget _buildMakerCheckerWorkflow(bool isMobile) {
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
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFBFDBFE)),
                  ),
                  child: Text('SOP Standar JTIK',
                      style: AppTheme.label(
                          color: AppTheme.primaryBlue,
                          fontWeight: FontWeight.w700)),
                ),
              ],
            ),
            const SizedBox(height: 28),
            const Divider(height: 1, color: AppTheme.borderLight),
            const SizedBox(height: 28),
            isMobile
                ? Column(
                    children: steps.map((s) => _buildStepItem(s)).toList())
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: steps
                        .map((s) => Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 8),
                                child: _buildStepItem(s),
                              ),
                            ))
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
                child: Text(s['tag'] as String,
                    style: AppTheme.label(
                        fontSize: 10.5,
                        color: color,
                        fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(s['title'] as String, style: AppTheme.cardTitle()),
          const SizedBox(height: 6),
          Text(s['desc'] as String,
              style: AppTheme.body(fontSize: 12, height: 1.5)),
        ],
      ),
    );
  }

  Widget _buildRosterDigitalSection(bool isMobile) {
    return FadeSlideIn(
      key: _rosterSectionKey,
      delay: const Duration(milliseconds: 500),
      child: RosterDigitalWidget(
        onBorrowKey: _handleBorrowKeyFromRoster,
      ),
    );
  }

  Widget _buildFooter() {
    return FadeSlideIn(
      delay: const Duration(milliseconds: 800),
      child: Column(
        children: [
          const Divider(height: 1, color: AppTheme.borderLight),
          const SizedBox(height: 28),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.shield_rounded,
                  size: 16, color: AppTheme.primaryBlue),
              const SizedBox(width: 8),
              Text(
                'Sistem Layanan Peminjaman Kunci Laboratorium & Ruangan',
                style: AppTheme.label(
                  fontSize: 13,
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Jurusan Teknologi Informasi dan Komputer — Politeknik Negeri Lhokseumawe',
            style: AppTheme.label(fontSize: 12, color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 4),
          Text(
            'Jl. Banda Aceh - Medan Km. 280.3 Buketrata, Lhokseumawe, Aceh 24301',
            style: AppTheme.label(fontSize: 11, color: AppTheme.textMuted),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  _HoverAnimatedButton (local private widget)
// ─────────────────────────────────────────────
class _HoverAnimatedButton extends StatefulWidget {
  final VoidCallback onTap;
  final bool isPrimary;
  final String label;
  final IconData icon;

  const _HoverAnimatedButton({
    required this.onTap,
    required this.isPrimary,
    required this.label,
    required this.icon,
  });

  @override
  State<_HoverAnimatedButton> createState() => _HoverAnimatedButtonState();
}

class _HoverAnimatedButtonState extends State<_HoverAnimatedButton>
    with SingleTickerProviderStateMixin {
  bool _isHovered = false;
  late AnimationController _pressCtrl;
  late Animation<double> _pressScale;

  @override
  void initState() {
    super.initState();
    _pressCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
    );
    _pressScale = Tween<double>(begin: 1.0, end: 0.96)
        .animate(CurvedAnimation(parent: _pressCtrl, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _pressCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTapDown: (_) => _pressCtrl.forward(),
        onTapUp: (_) {
          _pressCtrl.reverse();
          widget.onTap();
        },
        onTapCancel: () => _pressCtrl.reverse(),
        child: ScaleTransition(
          scale: _pressScale,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            transform:
                Matrix4.translationValues(0, _isHovered ? -4 : 0, 0),
            padding:
                const EdgeInsets.symmetric(horizontal: 24, vertical: 15),
            decoration: BoxDecoration(
              color: widget.isPrimary ? AppTheme.primaryBlue : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: widget.isPrimary
                    ? AppTheme.primaryBlue
                    : (_isHovered
                        ? AppTheme.primaryBlue
                        : AppTheme.borderLight),
                width: 1.4,
              ),
              boxShadow: _isHovered
                  ? [
                      BoxShadow(
                        color: widget.isPrimary
                            ? AppTheme.primaryBlue.withValues(alpha: 0.28)
                            : const Color(0xFF0F172A).withValues(alpha: 0.08),
                        blurRadius: 22,
                        offset: const Offset(0, 8),
                      ),
                    ]
                  : AppTheme.softShadow,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  widget.icon,
                  color: widget.isPrimary
                      ? Colors.white
                      : AppTheme.primaryBlue,
                  size: 18,
                ),
                const SizedBox(width: 10),
                Text(
                  widget.label,
                  style: AppTheme.label(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: widget.isPrimary
                        ? Colors.white
                        : AppTheme.primaryBlue,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
