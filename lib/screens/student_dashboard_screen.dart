import 'dart:async';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/user_profile.dart';
import '../models/roster_item.dart';
import '../services/supabase_service.dart';
import '../widgets/ambient_background.dart';
import '../widgets/roster_digital_widget.dart';
import '../widgets/dialogs/loan_request_dialog.dart';
import 'welcome_screen.dart';

// Modular Student Dashboard Widgets
import '../widgets/student/student_account_locked_banner.dart';
import '../widgets/student/student_greeting_card.dart';
import '../widgets/student/student_stats_row.dart';
import '../widgets/student/student_active_loans_section.dart';

class StudentDashboardScreen extends StatefulWidget {
  final UserProfile user;

  const StudentDashboardScreen({super.key, required this.user});

  @override
  State<StudentDashboardScreen> createState() => _StudentDashboardScreenState();
}

class _StudentDashboardScreenState extends State<StudentDashboardScreen> {
  final SupabaseService _supabaseService = SupabaseService();
  late UserProfile _currentUserProfile;
  UserProfile get _user => _currentUserProfile;

  bool _isLoading = false;
  List<Map<String, dynamic>> _loans = [];
  bool _showRoster = false;
  Timer? _verificationPollTimer;

  @override
  void initState() {
    super.initState();
    _currentUserProfile = widget.user;
    _loadLoans();
    if (!_user.isVerified) {
      _pollVerificationStatus();
      // Auto-poll status verifikasi Maker setiap 4 detik saat akun masih terkunci
      _verificationPollTimer = Timer.periodic(const Duration(seconds: 4), (_) {
        if (!_user.isVerified) {
          _pollVerificationStatus();
        } else {
          _verificationPollTimer?.cancel();
        }
      });
    }
  }

  @override
  void dispose() {
    _verificationPollTimer?.cancel();
    super.dispose();
  }

  Future<void> _pollVerificationStatus({bool showFeedback = false}) async {
    final isApproved =
        await _supabaseService.checkUserVerification(_user.id, _user.username);
    if (isApproved && mounted) {
      setState(() {
        _currentUserProfile = _currentUserProfile.copyWith(
          isVerified: true,
          verificationStatus: 'VERIFIED',
        );
      });
      _verificationPollTimer?.cancel();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppTheme.success,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          content: Row(
            children: const [
              Icon(Icons.verified_rounded, color: Colors.white, size: 20),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Selamat! Akun Anda telah disetujui & dibuka kuncinya oleh Petugas Loket (Maker).',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      );
    } else if (showFeedback && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content:
              Text('Akun masih dalam antrean verifikasi Petugas Loket (Maker).'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _loadLoans() async {
    setState(() => _isLoading = true);
    final data = await _supabaseService.fetchActiveLoans();
    if (mounted) {
      setState(() {
        _loans = data.where((l) {
          final p = l['purpose']?.toString() ?? '';
          final rc = l['request_code']?.toString() ?? '';
          final room = l['room_code']?.toString();
          return !p.startsWith('ACCOUNT_VERIFICATION') &&
              !rc.startsWith('ACC-VERIF') &&
              room != null &&
              room != 'null' &&
              room.isNotEmpty;
        }).toList();
        _isLoading = false;
      });
    }
  }

  void _handleLogout() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Konfirmasi Keluar', style: AppTheme.cardTitle()),
        content: Text(
          'Apakah Anda yakin ingin keluar dari sesi layanan kunci laboratorium?',
          style: AppTheme.body(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text('Batal',
                style: AppTheme.label(color: AppTheme.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              _supabaseService.logout();
              Navigator.of(ctx).pop();
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const WelcomeScreen()),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.danger,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
  }

  void _openNewLoanDialog([RosterScheduleItem? rosterItem]) {
    if (!_user.isVerified) {
      _showAccountLockedDialog();
      return;
    }

    LoanRequestDialog.show(
      context: context,
      rosterItem: rosterItem,
      onLoanSubmitted: _loadLoans,
    );
  }

  void _showAccountLockedDialog() {
    StudentAccountLockedDialog.show(context, _user);
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 800;

    return Scaffold(
      body: AmbientBackground(
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.only(
                  top: 100, bottom: 60, left: 24, right: 24),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1140),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. User Greeting Card
                      StudentGreetingCard(
                        user: _user,
                        isMobile: isMobile,
                        onBorrowKeyTap: () => _openNewLoanDialog(),
                        onLogoutTap: _handleLogout,
                      ),

                      if (!_user.isVerified) ...[
                        const SizedBox(height: 20),
                        StudentAccountLockedBanner(
                          user: _user,
                          onShowGuide: _showAccountLockedDialog,
                        ),
                      ],

                      const SizedBox(height: 24),

                      // 2. Quick Stats Row
                      StudentStatsRow(loans: _loans, isMobile: isMobile),

                      const SizedBox(height: 28),

                      // 3. Active Key Loans & Stepper
                      StudentActiveLoansSection(
                        user: _user,
                        loans: _loans,
                        isLoading: _isLoading,
                        isMobile: isMobile,
                        onShowLockedDialog: _showAccountLockedDialog,
                        onPollVerificationStatus: () =>
                            _pollVerificationStatus(showFeedback: true),
                        onOpenLoanDialog: () => _openNewLoanDialog(),
                      ),

                      const SizedBox(height: 36),

                      // 4. Roster Digital PBM Toggle / Section
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Cek Jadwal Ruangan Sebelum Meminjam',
                                  style: AppTheme.sectionTitle(fontSize: 19)),
                              Text('Integrasi Roster Digital PBM Jurusan TIK PNL',
                                  style: AppTheme.body(fontSize: 13)),
                            ],
                          ),
                          ElevatedButton.icon(
                            onPressed: () =>
                                setState(() => _showRoster = !_showRoster),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _showRoster
                                  ? AppTheme.surfaceMuted
                                  : AppTheme.primaryBlue,
                              foregroundColor: _showRoster
                                  ? AppTheme.textPrimary
                                  : Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                            ),
                            icon: Icon(
                              _showRoster
                                  ? Icons.keyboard_arrow_up_rounded
                                  : Icons.calendar_month_rounded,
                              size: 18,
                            ),
                            label: Text(
                              _showRoster
                                  ? 'Tutup Roster'
                                  : 'Buka Roster Digital',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700, fontSize: 13),
                            ),
                          ),
                        ],
                      ),

                      if (_showRoster) ...[
                        const SizedBox(height: 18),
                        RosterDigitalWidget(
                          onBorrowKey: (item) => _openNewLoanDialog(item),
                          userProdi: _user.prodi,
                          lockUserProdi: true,
                        ),
                      ],

                      const SizedBox(height: 48),

                      // 5. Footer Info
                      _buildFooter(),
                    ],
                  ),
                ),
              ),
            ),

            // Top Floating Dynamic Island for Student
            _buildStudentDynamicIsland(isMobile),
          ],
        ),
      ),
    );
  }

  Widget _buildStudentDynamicIsland(bool isMobile) {
    if (!_user.isVerified) {
      return Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.only(top: 18),
          child: Container(
            width: isMobile ? MediaQuery.of(context).size.width - 32 : 560,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.96),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: const Color(0xFFFDE68A), width: 1.3),
              boxShadow: AppTheme.islandShadow,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(7),
                      decoration: const BoxDecoration(
                        color: Color(0xFFFEF3C7),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.lock_clock_rounded,
                          color: Color(0xFFB45309), size: 16),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Akun Belum Diverifikasi • Fitur Terkunci',
                          style: AppTheme.label(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF92400E)),
                        ),
                        Text(
                          'Tunjukkan KTM fisik ke Petugas Loket (Maker) di Gedung JTIK',
                          style: AppTheme.label(
                              fontSize: 10.5, color: AppTheme.textSecondary),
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
                    border: Border.all(color: const Color(0xFFFDE68A)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Icon(Icons.lock_outline_rounded,
                          size: 12, color: Color(0xFFB45309)),
                      SizedBox(width: 4),
                      Text('LOCKED',
                          style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFFB45309))),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Align(
      alignment: Alignment.topCenter,
      child: Padding(
        padding: const EdgeInsets.only(top: 18),
        child: Container(
          width: isMobile ? MediaQuery.of(context).size.width - 32 : 540,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.96),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: const Color(0xFF93C5FD), width: 1.3),
            boxShadow: AppTheme.islandShadow,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(7),
                    decoration: const BoxDecoration(
                      color: Color(0xFFEFF6FF),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.vpn_key_rounded,
                        color: AppTheme.primaryBlue, size: 16),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Lab RPL TIK.204 • Aktif Digunakan',
                        style: AppTheme.label(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary),
                      ),
                      Text(
                        'Sisa Waktu: 01:45:00 • 2 Petugas Disahkan',
                        style: AppTheme.label(
                            fontSize: 10.5, color: AppTheme.textSecondary),
                      ),
                    ],
                  ),
                ],
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.successLight,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFA7F3D0)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                          color: AppTheme.success, shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'IN-USE',
                      style: AppTheme.label(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF065F46)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return Column(
      children: [
        const Divider(height: 1, color: AppTheme.borderLight),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.shield_rounded, size: 16, color: AppTheme.primaryBlue),
            SizedBox(width: 8),
            Text(
              'Dashboard Mahasiswa — Terhubung Supabase Database Cloud & RLS Active',
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textSecondary),
            ),
          ],
        ),
      ],
    );
  }
}
