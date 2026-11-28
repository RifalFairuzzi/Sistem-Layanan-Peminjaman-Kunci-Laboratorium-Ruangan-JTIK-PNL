import 'dart:async';
import 'package:flutter/material.dart';
import '../models/user_profile.dart';
import '../services/supabase_service.dart';
import '../theme/app_theme.dart';
import '../widgets/ambient_background.dart';

// Modular Maker Dashboard Components
import '../widgets/maker/maker_header_card.dart';
import '../widgets/maker/maker_stats_row.dart';
import '../widgets/maker/maker_loan_requests_tab.dart';
import '../widgets/maker/maker_user_verification_tab.dart';

class MakerDashboardScreen extends StatefulWidget {
  final UserProfile user;

  const MakerDashboardScreen({super.key, required this.user});

  @override
  State<MakerDashboardScreen> createState() => _MakerDashboardScreenState();
}

class _MakerDashboardScreenState extends State<MakerDashboardScreen>
    with SingleTickerProviderStateMixin {
  final SupabaseService _supabaseService = SupabaseService();
  late TabController _tabController;
  int _currentTabIndex = 0;
  bool _showRoster = false;
  final TextEditingController _searchUserController = TextEditingController();
  String _userSearchQuery = '';

  // 1. Antrean Pengajuan Peminjaman Kunci Lab — realtime dari Supabase
  final List<Map<String, dynamic>> _incomingRequests = [];
  bool _isLoadingLoans = true;

  // 2. Antrean Verifikasi Akun Pengguna Baru (Mahasiswa / Dosen) - Realtime dari Supabase
  List<Map<String, dynamic>> _pendingUsers = [];

  // 3. Riwayat Akun Pengguna yang Telah Diverifikasi / Diaktifkan
  List<Map<String, dynamic>> _verifiedUsersHistory = [];

  bool _isLoadingUsers = true;
  Timer? _realtimeRefreshTimer;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (mounted) setState(() => _currentTabIndex = _tabController.index);
    });
    _loadRealtimeUsersFromSupabase();
    _loadRealtimeLoanRequests();
    // Sinkronisasi otomatis realtime setiap 5 detik dengan Supabase
    _realtimeRefreshTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      _loadRealtimeUsersFromSupabase();
      _loadRealtimeLoanRequests();
    });
  }

  @override
  void dispose() {
    _realtimeRefreshTimer?.cancel();
    _tabController.dispose();
    _searchUserController.dispose();
    super.dispose();
  }

  Future<void> _loadRealtimeLoanRequests() async {
    try {
      final data = await _supabaseService.fetchMakerPendingLoans();
      if (mounted) {
        setState(() {
          _incomingRequests
            ..clear()
            ..addAll(data);
          _isLoadingLoans = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoadingLoans = false);
    }
  }

  Future<void> _loadRealtimeUsersFromSupabase() async {
    try {
      final data = await _supabaseService.fetchUserRegistrationsWithStatus();
      if (mounted) {
        setState(() {
          _pendingUsers = data['pending'] ?? [];
          _verifiedUsersHistory = data['verified'] ?? [];
          _isLoadingUsers = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoadingUsers = false);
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
          'Apakah Anda yakin ingin keluar dari sesi Loket Pelayanan / Petugas Maker?',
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
              Navigator.of(context).pop();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.danger,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
  }

  // ── Aksi Tab 1: Peminjaman Kunci ───────────────────────────────────────────
  void _approveByMaker(int index) {
    final req = _incomingRequests[index];

    setState(() {
      _incomingRequests.removeAt(index);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppTheme.success,
        behavior: SnackBarBehavior.floating,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        content: Row(
          children: [
            const Icon(Icons.check_circle_rounded,
                color: Colors.white, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Pengajuan ${req['id']} (${req['student_name']}) Berhasil Diverifikasi! Diteruskan ke Petugas Checker.',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _rejectByMaker(int index) {
    final req = _incomingRequests[index];
    final noteController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Tolak Berkas Peminjaman', style: AppTheme.cardTitle()),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Berikan alasan penolakan untuk ${req['student_name']} (${req['id']}):',
              style: AppTheme.body(fontSize: 13),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: noteController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText:
                    'Contoh: Jadwal bentrok dengan perkuliahan reguler / KTM tidak valid.',
                hintStyle: const TextStyle(
                    fontSize: 12.5, color: AppTheme.textMuted),
                filled: true,
                fillColor: AppTheme.surfaceMuted,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppTheme.borderLight),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text('Batal',
                style: AppTheme.label(color: AppTheme.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              setState(() {
                _incomingRequests.removeAt(index);
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  backgroundColor: AppTheme.danger,
                  content: Text(
                      'Pengajuan ${req['id']} telah ditolak oleh Petugas Maker.'),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.danger,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Konfirmasi Tolak'),
          ),
        ],
      ),
    );
  }

  // ── Aksi Tab 2: Verifikasi Akun Pengguna (Mahasiswa / Dosen) ────────────────
  void _approveUserAccount(int index) {
    final user = _pendingUsers[index];
    setState(() {
      _pendingUsers.removeAt(index);
      _verifiedUsersHistory.insert(0, {
        'id': user['id'],
        'student_name': user['student_name'],
        'nim': user['nim'],
        'prodi': user['prodi'],
        'verified_at': 'Baru saja (${TimeOfDay.now().format(context)} WIB)',
        'verified_by': '${widget.user.nimNip} (Maker)',
        'status': 'VERIFIED',
        'user_type': user['user_type'],
      });
    });

    _supabaseService.verifyUserAccount(
      userId: user['id'],
      makerId: widget.user.nimNip,
      approve: true,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppTheme.success,
        behavior: SnackBarBehavior.floating,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        content: Row(
          children: [
            const Icon(Icons.verified_user_rounded,
                color: Colors.white, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Akun ${user['user_type']} "${user['student_name']}" (NIM/NIP: ${user['nim']}) Berhasil Diverifikasi! Dashboard pemohon kini TERBUKA.',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _rejectUserAccount(int index) {
    final user = _pendingUsers[index];
    final reasonController = TextEditingController(
      text:
          'KTM fisik tidak valid atau belum terdaftar aktif di PDDikti JTIK.',
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF2F2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.person_off_rounded,
                  color: AppTheme.danger, size: 20),
            ),
            const SizedBox(width: 10),
            Text('Tolak Akun Pengguna',
                style: AppTheme.cardTitle(fontSize: 16)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Nama: ${user['student_name']} (NIM/NIP: ${user['nim']})',
              style: AppTheme.body(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            const Text(
              'Alasan Penolakan Akun (akan tercatat di sistem audit):',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: reasonController,
              maxLines: 2,
              decoration: InputDecoration(
                filled: true,
                fillColor: AppTheme.surfaceMuted,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: AppTheme.borderLight),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text('Batal',
                style: AppTheme.label(color: AppTheme.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              setState(() {
                _pendingUsers.removeAt(index);
              });
              _supabaseService.verifyUserAccount(
                userId: user['id'],
                makerId: widget.user.nimNip,
                approve: false,
                reason: reasonController.text,
              );
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  backgroundColor: AppTheme.danger,
                  behavior: SnackBarBehavior.floating,
                  content: Text(
                      'Akun ${user['student_name']} telah ditolak verifikasinya.'),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.danger,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Tolak Akun'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 800;

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: AmbientBackground(
        child: SafeArea(
          child: Column(
            children: [
              // 1. Dynamic Island Maker
              _buildMakerDynamicIsland(isMobile),

              // 2. Main Content
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: isMobile ? 16 : 36,
                    vertical: 20,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1140),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // 1. Header Petugas Loket (Maker)
                          MakerHeaderCard(
                            user: widget.user,
                            isMobile: isMobile,
                            onLogout: _handleLogout,
                          ),
                          const SizedBox(height: 24),

                          // 2. Statistik Loket Maker
                          MakerStatsRow(
                            incomingLoansCount: _incomingRequests.length,
                            pendingUsersCount: _pendingUsers.length,
                            verifiedUsersCount: _verifiedUsersHistory.length,
                            isMobile: isMobile,
                          ),
                          const SizedBox(height: 26),

                          // 3. Tab Bar Navigasi
                          _buildTabBar(),
                          const SizedBox(height: 22),

                          // 4. Konten Tab Aktif
                          if (_currentTabIndex == 0)
                            MakerLoanRequestsTab(
                              incomingRequests: _incomingRequests,
                              isLoadingLoans: _isLoadingLoans,
                              showRoster: _showRoster,
                              isMobile: isMobile,
                              onToggleRoster: () =>
                                  setState(() => _showRoster = !_showRoster),
                              onApprove: _approveByMaker,
                              onReject: _rejectByMaker,
                            ),
                          if (_currentTabIndex == 1)
                            MakerUserVerificationTab(
                              pendingUsers: _pendingUsers,
                              verifiedUsersHistory: _verifiedUsersHistory,
                              searchController: _searchUserController,
                              searchQuery: _userSearchQuery,
                              isLoadingUsers: _isLoadingUsers,
                              isMobile: isMobile,
                              onSearchChanged: (val) =>
                                  setState(() => _userSearchQuery = val.trim()),
                              onClearSearch: () => setState(() {
                                _searchUserController.clear();
                                _userSearchQuery = '';
                              }),
                              onRefresh: () {
                                setState(() => _isLoadingUsers = true);
                                _loadRealtimeUsersFromSupabase();
                              },
                              onApprove: _approveUserAccount,
                              onReject: _rejectUserAccount,
                            ),

                          const SizedBox(height: 40),
                          Center(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.security_rounded,
                                    size: 16, color: AppTheme.primaryBlue),
                                const SizedBox(width: 8),
                                Text(
                                  'Pos Pelayanan Loket JTIK PNL • Four-Eyes Control Tahap 1 (Gatekeeper Identitas & Peminjaman)',
                                  style: AppTheme.label(
                                      fontSize: 11.5,
                                      color: AppTheme.textSecondary),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.borderLight),
      ),
      padding: const EdgeInsets.all(4),
      child: TabBar(
        controller: _tabController,
        dividerColor: Colors.transparent,
        dividerHeight: 0,
        indicatorSize: TabBarIndicatorSize.tab,
        splashBorderRadius: BorderRadius.circular(10),
        splashFactory: InkSparkle.splashFactory,
        overlayColor: WidgetStateProperty.resolveWith<Color?>((states) {
          if (states.contains(WidgetState.pressed)) {
            return AppTheme.primaryBlue.withValues(alpha: 0.08);
          }
          if (states.contains(WidgetState.hovered)) {
            return Colors.black.withValues(alpha: 0.03);
          }
          return null;
        }),
        indicator: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        labelColor: AppTheme.primaryBlue,
        unselectedLabelColor: AppTheme.textSecondary,
        labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
        unselectedLabelStyle:
            const TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
        tabs: [
          Tab(
            icon: const Icon(Icons.vpn_key_rounded, size: 18),
            text: 'Verifikasi Peminjaman Kunci (${_incomingRequests.length})',
          ),
          Tab(
            icon: const Icon(Icons.how_to_reg_rounded, size: 18),
            text: 'Verifikasi Akun Mahasiswa / Dosen (${_pendingUsers.length})',
          ),
        ],
      ),
    );
  }

  Widget _buildMakerDynamicIsland(bool isMobile) {
    return Align(
      alignment: Alignment.topCenter,
      child: Padding(
        padding: const EdgeInsets.only(top: 14),
        child: Container(
          width: isMobile ? MediaQuery.of(context).size.width - 32 : 580,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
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
                        color: Color(0xFFEFF6FF), shape: BoxShape.circle),
                    child: const Icon(Icons.assignment_ind_rounded,
                        color: AppTheme.primaryBlue, size: 16),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Loket Pelayanan Kunci • Petugas Maker',
                        style: AppTheme.label(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary),
                      ),
                      Text(
                        '${_incomingRequests.length} Kunci Lab • ${_pendingUsers.length} Akun Menunggu ACC',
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
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFBFDBFE)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(Icons.verified_user_rounded,
                        size: 13, color: AppTheme.primaryBlue),
                    SizedBox(width: 5),
                    Text(
                      'Maker Gate 1 Active',
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.primaryBlue),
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
}
