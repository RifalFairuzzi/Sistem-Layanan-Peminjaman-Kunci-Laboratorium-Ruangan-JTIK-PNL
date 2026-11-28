import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/ambient_background.dart';
import '../widgets/dynamic_island.dart';
import '../widgets/auth_dialogs.dart';
import '../widgets/animated_widgets.dart';
import '../widgets/roster_digital_widget.dart';
import '../models/roster_item.dart';

// Modular Welcome Components
import '../widgets/welcome/welcome_hero_section.dart';
import '../widgets/welcome/welcome_security_pillars.dart';
import '../widgets/welcome/welcome_maker_checker_workflow.dart';
import '../widgets/welcome/welcome_registration_timeline.dart';
import '../widgets/welcome/welcome_footer.dart';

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

    // Single master timeline — 1500ms total
    _masterCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _badgeFade = CurvedAnimation(
      parent: _masterCtrl,
      curve: const Interval(0.0, 0.3, curve: Curves.easeOut),
    );
    _badgeSlide = Tween<Offset>(begin: const Offset(0, -0.5), end: Offset.zero)
        .animate(CurvedAnimation(
      parent: _masterCtrl,
      curve: const Interval(0.0, 0.35, curve: Curves.easeOutBack),
    ));

    _heroFade = CurvedAnimation(
      parent: _masterCtrl,
      curve: const Interval(0.10, 0.60, curve: Curves.easeOut),
    );
    _heroSlide = Tween<Offset>(begin: const Offset(0, 0.12), end: Offset.zero)
        .animate(CurvedAnimation(
      parent: _masterCtrl,
      curve: const Interval(0.10, 0.65, curve: Curves.easeOutCubic),
    ));

    _subFade = CurvedAnimation(
      parent: _masterCtrl,
      curve: const Interval(0.25, 0.75, curve: Curves.easeOut),
    );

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

  void _scrollToLabs() => _scrollToRoster();

  void _scrollToRoster() {
    final ctx = _rosterSectionKey.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeInOutCubic,
      );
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
        context: context,
        onSwitchToRegister: _openRegister,
      );

  void _openRegister() => AuthDialogs.showRegisterDialog(
        context: context,
        onSwitchToLogin: _openLogin,
      );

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
                        horizontal: isMobile ? 20 : 36,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // 1. Hero Section (Badge, Big Titles, Subtitle, Feature Chips, Action Buttons)
                          WelcomeHeroSection(
                            isMobile: isMobile,
                            badgeFade: _badgeFade,
                            badgeSlide: _badgeSlide,
                            heroFade: _heroFade,
                            heroSlide: _heroSlide,
                            subFade: _subFade,
                            buttonFade: _buttonFade,
                            buttonSlide: _buttonSlide,
                            onLoginTap: _openLogin,
                            onRegisterTap: _openRegister,
                            onRosterTap: _scrollToRoster,
                          ),
                          const SizedBox(height: 56),

                          // 2. Timeline Prosedur Pendaftaran & Aktivasi Akun (Mahasiswa, Dosen, Maker, Checker)
                          WelcomeRegistrationTimeline(
                            isMobile: isMobile,
                            onRegisterTap: _openRegister,
                            onLoginTap: _openLogin,
                          ),
                          const SizedBox(height: 56),

                          // 3. 4 Pilar Keamanan JTIK
                          WelcomeSecurityPillars(isMobile: isMobile),
                          const SizedBox(height: 64),

                          // 4. Alur Prosedur SOP Peminjaman (Maker-Checker 4 Tahap)
                          WelcomeMakerCheckerWorkflow(isMobile: isMobile),
                          const SizedBox(height: 64),

                          // 5. Roster Digital Perkuliahan JTIK
                          FadeSlideIn(
                            key: _rosterSectionKey,
                            delay: const Duration(milliseconds: 500),
                            child: RosterDigitalWidget(
                              onBorrowKey: _handleBorrowKeyFromRoster,
                            ),
                          ),
                          const SizedBox(height: 70),

                          // 6. Footer Sistem JTIK
                          const WelcomeFooter(),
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
}
