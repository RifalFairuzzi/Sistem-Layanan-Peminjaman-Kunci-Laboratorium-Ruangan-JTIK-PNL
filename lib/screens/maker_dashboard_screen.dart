import 'dart:async';
import 'package:flutter/material.dart';
import '../models/user_profile.dart';
import '../services/supabase_service.dart';
import '../theme/app_theme.dart';
import '../widgets/ambient_background.dart';
import '../widgets/roster_digital_widget.dart';

class MakerDashboardScreen extends StatefulWidget {
  final UserProfile user;

  const MakerDashboardScreen({super.key, required this.user});

  @override
  State<MakerDashboardScreen> createState() => _MakerDashboardScreenState();
}

class _MakerDashboardScreenState extends State<MakerDashboardScreen> with SingleTickerProviderStateMixin {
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
            child: Text('Batal', style: AppTheme.label(color: AppTheme.textSecondary)),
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
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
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

    // Hapus secara optimistic dari UI, reload berikutnya akan sinkronisasi
    setState(() {
      _incomingRequests.removeAt(index);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppTheme.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        content: Row(
          children: [
            const Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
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
            Text('Berikan alasan penolakan untuk ${req['student_name']} (${req['id']}):', style: AppTheme.body(fontSize: 13)),
            const SizedBox(height: 12),
            TextField(
              controller: noteController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Contoh: Jadwal bentrok dengan perkuliahan reguler / KTM tidak valid.',
                hintStyle: const TextStyle(fontSize: 12.5, color: AppTheme.textMuted),
                filled: true,
                fillColor: AppTheme.surfaceMuted,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppTheme.borderLight)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text('Batal', style: AppTheme.label(color: AppTheme.textSecondary)),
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
                  content: Text('Pengajuan ${req['id']} telah ditolak oleh Petugas Maker.'),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.danger,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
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

    // Panggil Supabase patch secara asynchronous di background
    _supabaseService.verifyUserAccount(
      userId: user['id'],
      makerId: widget.user.nimNip,
      approve: true,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppTheme.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        content: Row(
          children: [
            const Icon(Icons.verified_user_rounded, color: Colors.white, size: 20),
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
    final reasonController = TextEditingController(text: 'KTM fisik tidak valid atau belum terdaftar aktif di PDDikti JTIK.');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: const Color(0xFFFEF2F2), borderRadius: BorderRadius.circular(10)),
              child: const Icon(Icons.person_off_rounded, color: AppTheme.danger, size: 20),
            ),
            const SizedBox(width: 10),
            Text('Tolak Akun Pengguna', style: AppTheme.cardTitle(fontSize: 16)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Nama: ${user['student_name']} (NIM/NIP: ${user['nim']})', style: AppTheme.body(fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            const Text('Alasan Penolakan Akun (akan tercatat di sistem audit):', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            TextField(
              controller: reasonController,
              maxLines: 2,
              decoration: InputDecoration(
                filled: true,
                fillColor: AppTheme.surfaceMuted,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppTheme.borderLight)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text('Batal', style: AppTheme.label(color: AppTheme.textSecondary)),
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
                  content: Text('Akun ${user['student_name']} telah ditolak verifikasinya.'),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.danger,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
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
                  padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 36, vertical: 20),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1140),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Header Petugas Loket (Maker)
                          _buildMakerHeaderCard(isMobile),

                          const SizedBox(height: 24),

                          // Statistik Loket Maker
                          _buildMakerStats(isMobile),

                          const SizedBox(height: 26),

                          // Tab Navigasi: Peminjaman Kunci vs Verifikasi Akun Pengguna
                          _buildTabBar(),

                          const SizedBox(height: 22),

                          // Konten Tab Aktif
                          if (_currentTabIndex == 0) _buildLoanRequestsTab(isMobile),
                          if (_currentTabIndex == 1) _buildUserVerificationTab(isMobile),

                          const SizedBox(height: 40),
                          Center(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.security_rounded, size: 16, color: AppTheme.primaryBlue),
                                const SizedBox(width: 8),
                                Text(
                                  'Pos Pelayanan Loket JTIK PNL • Four-Eyes Control Tahap 1 (Gatekeeper Identitas & Peminjaman)',
                                  style: AppTheme.label(fontSize: 11.5, color: AppTheme.textSecondary),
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
        unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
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

  // ── TAB 1: Antrean Pengajuan Peminjaman Laboratorium ────────────────────────
  Widget _buildLoanRequestsTab(bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Antrean Pengajuan di Meja Loket (Pending Maker)', style: AppTheme.sectionTitle(fontSize: 18)),
                Text('Periksa kelayakan KTM/NIP, surat pengantar, dan ketiadaan bentrok jadwal.', style: AppTheme.body(fontSize: 13)),
              ],
            ),
            ElevatedButton.icon(
              onPressed: () => setState(() => _showRoster = !_showRoster),
              style: ElevatedButton.styleFrom(
                backgroundColor: _showRoster ? AppTheme.surfaceMuted : AppTheme.primaryBlue,
                foregroundColor: _showRoster ? AppTheme.textPrimary : Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              ),
              icon: Icon(_showRoster ? Icons.close_rounded : Icons.calendar_month_rounded, size: 16),
              label: Text(_showRoster ? 'Tutup Roster' : 'Cek Roster PBM', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
            ),
          ],
        ),

        if (_showRoster) ...[
          const SizedBox(height: 18),
          RosterDigitalWidget(
            onBorrowKey: (item) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(backgroundColor: AppTheme.primaryBlue, content: Text('Pemeriksaan ruangan ${item.room}')),
              );
            },
            userProdi: null,
            lockUserProdi: false,
          ),
        ],

        const SizedBox(height: 18),

        if (_isLoadingLoans)
          const Center(child: Padding(
            padding: EdgeInsets.symmetric(vertical: 32),
            child: CircularProgressIndicator(),
          ))
        else if (_incomingRequests.isEmpty)
          _buildEmptyLoanState()
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _incomingRequests.length,
            separatorBuilder: (ctx, idx) => const SizedBox(height: 14),
            itemBuilder: (ctx, idx) => _buildRequestCard(_incomingRequests[idx], idx, isMobile),
          ),
      ],
    );
  }

  // ── TAB 2: Verifikasi Akun Pengguna Baru (Mahasiswa / Dosen) ────────────────
  Widget _buildUserVerificationTab(bool isMobile) {
    final filteredUsers = _pendingUsers.where((u) {
      if (_userSearchQuery.isEmpty) return true;
      final q = _userSearchQuery.toLowerCase();
      final name = (u['student_name'] ?? '').toString().toLowerCase();
      final nim = (u['nim'] ?? '').toString().toLowerCase();
      final prodi = (u['prodi'] ?? '').toString().toLowerCase();
      return name.contains(q) || nim.contains(q) || prodi.contains(q);
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Banner Penjelasan Verifikasi Akun
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xFFEFF6FF),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFBFDBFE), width: 1.3),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                child: const Icon(Icons.shield_outlined, color: AppTheme.primaryBlue, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Gerbang Keamanan Identitas (Two-Tier Gatekeeping)', style: AppTheme.cardTitle(fontSize: 14.5, color: AppTheme.primaryBlue)),
                    const SizedBox(height: 3),
                    Text(
                      'Seluruh akun mahasiswa dan dosen yang baru mendaftar wajib diverifikasi secara fisik oleh Petugas Loket (Maker). Sebelum Anda menyetujui akun pemohon, seluruh fitur di dashboard pemohon akan terkunci total.',
                      style: AppTheme.body(fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 22),

        // Search Bar & Filter
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _searchUserController,
                onChanged: (val) => setState(() => _userSearchQuery = val.trim()),
                decoration: InputDecoration(
                  hintText: 'Cari pemohon berdasarkan Nama, NIM, atau Program Studi...',
                  hintStyle: const TextStyle(fontSize: 12.5, color: AppTheme.textMuted),
                  prefixIcon: const Icon(Icons.search_rounded, size: 20, color: AppTheme.textSecondary),
                  suffixIcon: _userSearchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded, size: 18),
                          onPressed: () => setState(() {
                            _searchUserController.clear();
                            _userSearchQuery = '';
                          }),
                        )
                      : null,
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppTheme.borderLight)),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppTheme.borderLight)),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF3C7),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFFDE68A)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.lock_clock_rounded, size: 18, color: Color(0xFFB45309)),
                  const SizedBox(width: 6),
                  Text('${_pendingUsers.length} Menunggu ACC', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFFB45309))),
                ],
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              onPressed: () {
                setState(() => _isLoadingUsers = true);
                _loadRealtimeUsersFromSupabase();
              },
              icon: const Icon(Icons.refresh_rounded, color: AppTheme.primaryBlue),
              tooltip: 'Segarkan Data Realtime dari Supabase',
            ),
          ],
        ),

        const SizedBox(height: 20),

        // Section A: Antrean Akun Menunggu Persetujuan
        Text('Daftar Pemohon Menunggu Verifikasi KTM / Identitas (${filteredUsers.length})', style: AppTheme.sectionTitle(fontSize: 16.5)),
        Text('Cocokkan foto, nama, dan NIM/NIP dengan KTM fisik pemohon yang hadir di loket.', style: AppTheme.body(fontSize: 12.5)),
        const SizedBox(height: 14),

        if (_isLoadingUsers && _pendingUsers.isEmpty)
          const Center(child: Padding(padding: EdgeInsets.all(28), child: CircularProgressIndicator()))
        else if (filteredUsers.isEmpty)
          _buildEmptyUsersState()
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: filteredUsers.length,
            separatorBuilder: (ctx, idx) => const SizedBox(height: 12),
            itemBuilder: (ctx, idx) => _buildUserCard(filteredUsers[idx], idx, isMobile),
          ),

        const SizedBox(height: 32),

        // Section B: Riwayat Akun yang Telah Diaktifkan
        Text('Riwayat Akun Telah Diaktifkan (${_verifiedUsersHistory.length})', style: AppTheme.sectionTitle(fontSize: 16.5)),
        Text('Pengguna berikut telah memiliki akses penuh untuk meminjam kunci laboratorium.', style: AppTheme.body(fontSize: 12.5)),
        const SizedBox(height: 14),

        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _verifiedUsersHistory.length,
          separatorBuilder: (ctx, idx) => const SizedBox(height: 10),
          itemBuilder: (ctx, idx) => _buildVerifiedUserCard(_verifiedUsersHistory[idx], isMobile),
        ),
      ],
    );
  }

  Widget _buildUserCard(Map<String, dynamic> user, int index, bool isMobile) {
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
                      color: isDosen ? const Color(0xFFEDE9FE) : const Color(0xFFEFF6FF),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Icon(
                        isDosen ? Icons.school_rounded : Icons.person_outline_rounded,
                        color: isDosen ? const Color(0xFF7C3AED) : AppTheme.primaryBlue,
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
                          Text(user['student_name'], style: AppTheme.cardTitle(fontSize: 15)),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: isDosen ? const Color(0xFFEDE9FE) : const Color(0xFFEFF6FF),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              user['user_type'] ?? 'Mahasiswa',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: isDosen ? const Color(0xFF6D28D9) : AppTheme.primaryBlue,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text('NIM / NIP: ${user['nim']} • ${user['prodi']}', style: AppTheme.label(fontSize: 12, color: AppTheme.textSecondary)),
                    ],
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: const Color(0xFFFEF3C7), borderRadius: BorderRadius.circular(20)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(Icons.lock_outline_rounded, size: 13, color: Color(0xFFB45309)),
                    SizedBox(width: 5),
                    Text('Dashboard Terkunci', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: Color(0xFFB45309))),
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
              Text('Terdaftar: ${user['registered_at']} • Email: ${user['email']}', style: AppTheme.label(fontSize: 11.5, color: AppTheme.textMuted)),
              Row(
                children: [
                  OutlinedButton.icon(
                    onPressed: () => _rejectUserAccount(index),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppTheme.danger),
                      foregroundColor: AppTheme.danger,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                    ),
                    icon: const Icon(Icons.close_rounded, size: 15),
                    label: const Text('Tolak Akun', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton.icon(
                    onPressed: () => _approveUserAccount(index),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.success,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                      elevation: 0,
                    ),
                    icon: const Icon(Icons.verified_rounded, size: 15),
                    label: const Text('Setujui & Buka Kunci Akun', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildVerifiedUserCard(Map<String, dynamic> item, bool isMobile) {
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
              const Icon(Icons.check_circle_rounded, color: AppTheme.success, size: 18),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${item['student_name']} (${item['nim']})', style: AppTheme.cardTitle(fontSize: 13.5)),
                  Text('${item['prodi']} • Diverifikasi oleh: ${item['verified_by']} • ${item['verified_at']}', style: AppTheme.label(fontSize: 11, color: AppTheme.textSecondary)),
                ],
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(color: AppTheme.successLight, borderRadius: BorderRadius.circular(6)),
            child: const Text('ACTIVE & VERIFIED', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Color(0xFF166534))),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyUsersState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppTheme.borderLight)),
      child: Center(
        child: Column(
          children: [
            const Icon(Icons.how_to_reg_rounded, size: 40, color: AppTheme.success),
            const SizedBox(height: 10),
            Text('Semua Akun Pengguna Telah Terverifikasi!', style: AppTheme.cardTitle(fontSize: 14.5)),
            const SizedBox(height: 4),
            Text('Tidak ada pendaftaran akun mahasiswa/dosen baru yang menunggu persetujuan Maker.', style: AppTheme.body(fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyLoanState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppTheme.borderLight)),
      child: Center(
        child: Column(
          children: [
            const Icon(Icons.done_all_rounded, size: 48, color: AppTheme.success),
            const SizedBox(height: 12),
            Text('Semua Berkas di Meja Loket Telah Selesai Diproses!', style: AppTheme.cardTitle()),
            const SizedBox(height: 6),
            Text('Tidak ada pengajuan peminjaman baru yang menunggu verifikasi Petugas Maker saat ini.', style: AppTheme.body(fontSize: 12.5)),
          ],
        ),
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
                    decoration: const BoxDecoration(color: Color(0xFFEFF6FF), shape: BoxShape.circle),
                    child: const Icon(Icons.assignment_ind_rounded, color: AppTheme.primaryBlue, size: 16),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Loket Pelayanan Kunci • Petugas Maker', style: AppTheme.label(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
                      Text('${_incomingRequests.length} Kunci Lab • ${_pendingUsers.length} Akun Menunggu ACC', style: AppTheme.label(fontSize: 10.5, color: AppTheme.textSecondary)),
                    ],
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFBFDBFE)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(Icons.verified_user_rounded, size: 13, color: AppTheme.primaryBlue),
                    SizedBox(width: 5),
                    Text('Maker Gate 1 Active', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.primaryBlue)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMakerHeaderCard(bool isMobile) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 20 : 28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFBFDBFE), width: 1.3),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Row(
        children: [
          Container(
            width: isMobile ? 52 : 64,
            height: isMobile ? 52 : 64,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [AppTheme.primaryBlue, AppTheme.skyBlue]),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: AppTheme.primaryBlue.withValues(alpha: 0.25), blurRadius: 14, offset: const Offset(0, 5)),
              ],
            ),
            child: const Center(
              child: Icon(Icons.support_agent_rounded, size: 30, color: Colors.white),
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        widget.user.fullName,
                        style: AppTheme.heroTitle(fontSize: isMobile ? 18 : 22),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3.5),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFFBFDBFE)),
                      ),
                      child: const Text(
                        'Petugas 1 (Maker / Resepsionis)',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.primaryBlue),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  'ID Petugas: ${widget.user.nimNip} • Pos Loket Pelayanan Jurusan TIK, Politeknik Negeri Lhokseumawe',
                  style: AppTheme.label(fontSize: 12.5, color: AppTheme.textSecondary),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: _handleLogout,
            icon: const Icon(Icons.logout_rounded, color: AppTheme.danger),
            tooltip: 'Keluar',
          ),
        ],
      ),
    );
  }

  Widget _buildMakerStats(bool isMobile) {
    final stats = [
      {'title': 'Pengajuan Kunci', 'value': '${_incomingRequests.length} Berkas', 'sub': 'Antrean di Meja Loket', 'icon': Icons.pending_actions_rounded, 'color': const Color(0xFFD97706)},
      {'title': 'Verifikasi Akun', 'value': '${_pendingUsers.length} Akun Baru', 'sub': 'Menunggu Validasi KTM', 'icon': Icons.how_to_reg_rounded, 'color': AppTheme.primaryBlue},
      {'title': 'Akun Telah Diaktifkan', 'value': '${_verifiedUsersHistory.length} Orang', 'sub': 'Akses Peminjaman Terbuka', 'icon': Icons.verified_user_rounded, 'color': AppTheme.success},
      {'title': 'Roster Terkoneksi', 'value': 'Gasal 26/27', 'sub': '4 Prodi JTIK PNL', 'icon': Icons.sync_rounded, 'color': AppTheme.skyBlue},
    ];

    return isMobile
        ? Column(children: stats.map((s) => Padding(padding: const EdgeInsets.only(bottom: 10), child: _buildStatItem(s))).toList())
        : Row(children: stats.map((s) => Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 5), child: _buildStatItem(s)))).toList());
  }

  Widget _buildStatItem(Map<String, dynamic> s) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderLight),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(s['title'], style: AppTheme.label(fontSize: 11.5, color: AppTheme.textSecondary)),
              Icon(s['icon'] as IconData, size: 18, color: s['color'] as Color),
            ],
          ),
          const SizedBox(height: 8),
          Text(s['value'], style: AppTheme.cardTitle(fontSize: 18)),
          const SizedBox(height: 3),
          Text(s['sub'], style: AppTheme.label(fontSize: 10.5, color: AppTheme.textMuted)),
        ],
      ),
    );
  }

  Widget _buildRequestCard(Map<String, dynamic> req, int index, bool isMobile) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFBFDBFE), width: 1.2),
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
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: const Color(0xFFEFF6FF), borderRadius: BorderRadius.circular(10)),
                    child: const Icon(Icons.person_rounded, color: AppTheme.primaryBlue, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(req['student_name'], style: AppTheme.cardTitle(fontSize: 15.5)),
                      Text('NIM: ${req['nim']} • ${req['prodi']}', style: AppTheme.label(fontSize: 12, color: AppTheme.textSecondary)),
                    ],
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: const Color(0xFFFEF3C7), borderRadius: BorderRadius.circular(20)),
                child: const Text('Menunggu Maker', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFFB45309))),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, color: AppTheme.borderLight),
          const SizedBox(height: 14),

          // Detail Ruangan & Keperluan
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Ruangan / Laboratorium:', style: AppTheme.label(fontSize: 11, color: AppTheme.textMuted)),
                    const SizedBox(height: 3),
                    Text('${req['room_code']} - ${req['room_name']}', style: AppTheme.cardTitle(fontSize: 13.5, color: AppTheme.primaryBlue)),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Jadwal Permintaan:', style: AppTheme.label(fontSize: 11, color: AppTheme.textMuted)),
                    const SizedBox(height: 3),
                    Text(req['duration'], style: AppTheme.label(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text('Keperluan: "${req['purpose']}"', style: AppTheme.body(fontSize: 12.5, color: AppTheme.textSecondary)),
          const SizedBox(height: 16),

          // Action Buttons: Approve / Reject
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              OutlinedButton.icon(
                onPressed: () => _rejectByMaker(index),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppTheme.danger),
                  foregroundColor: AppTheme.danger,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                ),
                icon: const Icon(Icons.close_rounded, size: 16),
                label: const Text('Tolak Berkas', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
              ),
              const SizedBox(width: 10),
              ElevatedButton.icon(
                onPressed: () => _approveByMaker(index),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.success,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  elevation: 0,
                ),
                icon: const Icon(Icons.check_rounded, size: 16),
                label: const Text('Loloskan ke Petugas 2 (Checker)', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
