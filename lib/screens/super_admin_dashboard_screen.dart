import 'package:flutter/material.dart';
import '../models/user_profile.dart';
import '../services/supabase_service.dart';
import '../theme/app_theme.dart';
import '../widgets/ambient_background.dart';
import '../widgets/roster_digital_widget.dart';
import 'student_dashboard_screen.dart';
import 'maker_dashboard_screen.dart';
import 'checker_dashboard_screen.dart';

class SuperAdminDashboardScreen extends StatefulWidget {
  final UserProfile user;

  const SuperAdminDashboardScreen({super.key, required this.user});

  @override
  State<SuperAdminDashboardScreen> createState() => _SuperAdminDashboardScreenState();
}

class _SuperAdminDashboardScreenState extends State<SuperAdminDashboardScreen> with SingleTickerProviderStateMixin {
  final SupabaseService _supabaseService = SupabaseService();
  late TabController _tabController;
  int _currentTabIndex = 0;

  // Mock list 14 Lab JTIK
  final List<Map<String, dynamic>> _labs = [
    {'code': 'TIK.101', 'name': 'Lab Sistem Operasi & Jaringan Terapan', 'floor': 'Gedung TIK Lt. 1', 'status': 'AVAILABLE', 'capacity': '30 PC'},
    {'code': 'TIK.102', 'name': 'Lab Komputasi Cerdas & Pengolahan Citra', 'floor': 'Gedung TIK Lt. 1', 'status': 'AVAILABLE', 'capacity': '32 PC'},
    {'code': 'TIK.103', 'name': 'Lab Basis Data & Pemrograman', 'floor': 'Gedung TIK Lt. 1', 'status': 'AVAILABLE', 'capacity': '32 PC'},
    {'code': 'TIK.104', 'name': 'Lab Rekayasa Algoritma & Struktur Data', 'floor': 'Gedung TIK Lt. 1', 'status': 'AVAILABLE', 'capacity': '30 PC'},
    {'code': 'TIK.105', 'name': 'Lab Software Engineering & Enterprise', 'floor': 'Gedung TIK Lt. 1', 'status': 'AVAILABLE', 'capacity': '32 PC'},
    {'code': 'TIK.106', 'name': 'Lab Pemrograman Berorientasi Objek', 'floor': 'Gedung TIK Lt. 1', 'status': 'AVAILABLE', 'capacity': '30 PC'},
    {'code': 'TIK.107', 'name': 'Lab Praktik Dasar Jaringan Komputer', 'floor': 'Gedung TIK Lt. 1', 'status': 'AVAILABLE', 'capacity': '28 PC'},
    {'code': 'TIK.108', 'name': 'Lab Administrasi Server & Cloud PNL', 'floor': 'Gedung TIK Lt. 1', 'status': 'MAINTENANCE', 'capacity': 'Rack Server'},
    {'code': 'TIK.109', 'name': 'Lab Cyber Security & Ethical Hacking', 'floor': 'Gedung TIK Lt. 1', 'status': 'AVAILABLE', 'capacity': '30 PC'},
    {'code': 'TIK.110', 'name': 'Lab Jaringan Virtual & Mikrotik Academy', 'floor': 'Gedung TIK Lt. 1', 'status': 'AVAILABLE', 'capacity': '32 PC'},
    {'code': 'TIK.201', 'name': 'Lab Multimedia Interaktif & Game Dev', 'floor': 'Gedung TIK Lt. 2', 'status': 'AVAILABLE', 'capacity': '32 PC'},
    {'code': 'TIK.202', 'name': 'Lab Animasi 3D & Sinematografi Digital', 'floor': 'Gedung TIK Lt. 2', 'status': 'AVAILABLE', 'capacity': '30 PC'},
    {'code': 'TIK.204', 'name': 'Lab Rekayasa Perangkat Lunak & Mobile', 'floor': 'Gedung TIK Lt. 2', 'status': 'IN_USE', 'borrower': 'rival (TRKJ)', 'capacity': '32 PC'},
    {'code': 'TDC.308', 'name': 'Studio Desain Komunikasi Visual & Kreatif', 'floor': 'Gedung TIK Lt. 3', 'status': 'AVAILABLE', 'capacity': '28 Mac'},
  ];

  // Tamper-Evident SHA-256 Mock Blocks
  final List<Map<String, dynamic>> _auditBlocks = [
    {
      'index': 4,
      'timestamp': 'Hari ini, 16:44:24 WIB',
      'action': 'USER_REGISTER_ADMIN',
      'actor': '197404242002121001 (Salahuddin, S.T., M.Cs.)',
      'prevHash': '7f8c12a0e4b89312...',
      'currentHash': 'd580d6fe614c4be4923de1d49fd5e5ed89c72e319bf834...',
      'status': 'VALID',
    },
    {
      'index': 3,
      'timestamp': 'Hari ini, 16:40:49 WIB',
      'action': 'USER_REGISTER_STUDENT',
      'actor': '2023903430077 (rival - TRKJ)',
      'prevHash': '3a19b88c72ff0192...',
      'currentHash': '7f8c12a0e4b893129841bbce8241049281bfca921471...',
      'status': 'VALID',
    },
    {
      'index': 2,
      'timestamp': 'Hari ini, 15:30:12 WIB',
      'action': 'KEY_LOAN_CHECKER_VERIFIED',
      'actor': 'PLP-CHECKER-02 (Petugas 2)',
      'prevHash': 'e3b0c44298fc1c14...',
      'currentHash': '3a19b88c72ff019284cb9128374910284719284bb120...',
      'status': 'VALID',
    },
    {
      'index': 1,
      'timestamp': 'Hari ini, 15:28:45 WIB',
      'action': 'KEY_LOAN_MAKER_VERIFIED',
      'actor': 'ASISTEN-MAKER-01 (Petugas 1)',
      'prevHash': '0000000000000000...',
      'currentHash': 'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b...',
      'status': 'VALID',
    },
    {
      'index': 0,
      'timestamp': '28 Agu 2026, 08:00:00 WIB',
      'action': 'GENESIS_BLOCK_INITIALIZED',
      'actor': 'SYSTEM_SECURE_INIT',
      'prevHash': '0000000000000000000000000000000000000000000000000000000000000000',
      'currentHash': '9f83bbca9248710294871bcde9124719284bbca9128471928410294812491204',
      'status': 'GENESIS',
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(() {
      if (mounted) setState(() => _currentTabIndex = _tabController.index);
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _handleLogout() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Konfirmasi Keluar', style: AppTheme.cardTitle()),
        content: Text(
          'Apakah Anda yakin ingin keluar dari sesi Super Admin / Ketua Jurusan TIK?',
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

  void _switchViewToStudent() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => StudentDashboardScreen(user: widget.user),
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
              // 1. Dynamic Island Eksekutif
              _buildExecutiveDynamicIsland(isMobile),

              // 2. Main Content
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: isMobile ? 16 : 36,
                    vertical: 20,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1200),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Kartu Identitas Ketua Jurusan (Kajur TIK)
                          _buildKajurHeaderCard(isMobile),

                          const SizedBox(height: 24),

                          // Ringkasan Statistik Eksekutif
                          _buildExecutiveStats(isMobile),

                          const SizedBox(height: 28),

                          // Tab Navigasi Pengawasan
                          _buildTabBar(),

                          const SizedBox(height: 24),

                          // Isi Tab Terpilih
                          if (_currentTabIndex == 0) _buildLabManagementTab(isMobile),
                          if (_currentTabIndex == 1) _buildMakerCheckerHubTab(isMobile),
                          if (_currentTabIndex == 2) _buildAuditLedgerTab(isMobile),
                          if (_currentTabIndex == 3) _buildRosterSupervisionTab(isMobile),

                          const SizedBox(height: 50),
                          Center(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.shield_rounded, size: 16, color: AppTheme.primaryBlue),
                                const SizedBox(width: 8),
                                Text(
                                  'Pusat Kendali Eksekutif JTIK PNL • Didukung Enkripsi Supabase TLS 1.3 & RLS Aktif',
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

  Widget _buildExecutiveDynamicIsland(bool isMobile) {
    return Align(
      alignment: Alignment.topCenter,
      child: Padding(
        padding: const EdgeInsets.only(top: 14),
        child: Container(
          width: isMobile ? MediaQuery.of(context).size.width - 32 : 620,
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
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFFBFDBFE)),
                    ),
                    child: const Icon(Icons.security_rounded, color: AppTheme.primaryBlue, size: 16),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Kajur Executive Command Center',
                        style: AppTheme.label(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppTheme.textPrimary),
                      ),
                      Text(
                        'Jurusan TIK PNL • 40+ Fasilitas Terhubung • TLS 1.3 Active',
                        style: AppTheme.label(fontSize: 10.5, color: AppTheme.textSecondary),
                      ),
                    ],
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0FDF4),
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
                        color: AppTheme.success,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      'Super Admin Mode',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF166534),
                      ),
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

  Widget _buildKajurHeaderCard(bool isMobile) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 20 : 28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFBFDBFE), width: 1.4),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Avatar
          Container(
            width: isMobile ? 54 : 68,
            height: isMobile ? 54 : 68,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.primaryBlue, Color(0xFF1E40AF)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primaryBlue.withValues(alpha: 0.28),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Center(
              child: Text(
                'S',
                style: TextStyle(
                  fontSize: isMobile ? 24 : 30,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(width: 18),

          // User Meta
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
                        color: const Color(0xFFFEF3C7),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFFFDE68A)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(Icons.workspace_premium_rounded, size: 14, color: Color(0xFFB45309)),
                          SizedBox(width: 4),
                          Text(
                            'Ketua Jurusan TIK',
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFFB45309)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'NIP: ${widget.user.nimNip} • Jurusan Teknologi Informasi & Komputer, Politeknik Negeri Lhokseumawe',
                  style: AppTheme.label(fontSize: 12.5, color: AppTheme.textSecondary),
                ),
              ],
            ),
          ),

          // Action buttons: Mode Switcher untuk fleksibilitas Kajur
          if (!isMobile) ...[
            OutlinedButton.icon(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => MakerDashboardScreen(user: widget.user))),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFF93C5FD)),
                foregroundColor: AppTheme.primaryBlue,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              ),
              icon: const Icon(Icons.support_agent_rounded, size: 16),
              label: const Text('Mode Loket (Maker)', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 11.5)),
            ),
            const SizedBox(width: 6),
            OutlinedButton.icon(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => CheckerDashboardScreen(user: widget.user))),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFF86EFAC)),
                foregroundColor: const Color(0xFF166534),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              ),
              icon: const Icon(Icons.vpn_key_rounded, size: 16),
              label: const Text('Mode Kunci (Checker)', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 11.5)),
            ),
            const SizedBox(width: 6),
            OutlinedButton.icon(
              onPressed: _switchViewToStudent,
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFFCBD5E1)),
                foregroundColor: AppTheme.textSecondary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              ),
              icon: const Icon(Icons.school_rounded, size: 16),
              label: const Text('Mode Peminjam', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 11.5)),
            ),
            const SizedBox(width: 8),
            IconButton(
              onPressed: _handleLogout,
              icon: const Icon(Icons.logout_rounded, color: AppTheme.danger),
              tooltip: 'Keluar Akun',
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildExecutiveStats(bool isMobile) {
    final stats = [
      {'title': 'Total Fasilitas', 'value': '40+ Ruang', 'sub': 'Lab & Kelas Terdaftar', 'icon': Icons.business_rounded, 'color': AppTheme.primaryBlue},
      {'title': 'Kunci Sedang Dipinjam', 'value': '1 Lab', 'sub': 'Lab RPL TIK.204', 'icon': Icons.vpn_key_rounded, 'color': const Color(0xFFD97706)},
      {'title': 'Audit Chain SHA-256', 'value': '100% Valid', 'sub': 'Rantai Blok Terkunci', 'icon': Icons.link_rounded, 'color': AppTheme.success},
      {'title': 'Maker-Checker Gate', 'value': 'Siap Otorisasi', 'sub': 'Dual Control Active', 'icon': Icons.verified_user_rounded, 'color': AppTheme.skyBlue},
    ];

    return isMobile
        ? Column(children: stats.map((s) => Padding(padding: const EdgeInsets.only(bottom: 12), child: _buildStatCard(s))).toList())
        : Row(children: stats.map((s) => Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 6), child: _buildStatCard(s)))).toList());
  }

  Widget _buildStatCard(Map<String, dynamic> s) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.borderLight),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(s['title'], style: AppTheme.label(fontSize: 12, color: AppTheme.textSecondary)),
              Icon(s['icon'] as IconData, size: 20, color: s['color'] as Color),
            ],
          ),
          const SizedBox(height: 10),
          Text(s['value'], style: AppTheme.cardTitle(fontSize: 19, color: AppTheme.textPrimary)),
          const SizedBox(height: 4),
          Text(s['sub'], style: AppTheme.label(fontSize: 11, color: AppTheme.textMuted)),
        ],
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
        isScrollable: true,
        indicator: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        labelColor: AppTheme.primaryBlue,
        unselectedLabelColor: AppTheme.textSecondary,
        labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
        unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
        tabs: const [
          Tab(icon: Icon(Icons.meeting_room_rounded, size: 18), text: 'Inventaris Lab & Kunci'),
          Tab(icon: Icon(Icons.how_to_reg_rounded, size: 18), text: 'Maker-Checker Approval'),
          Tab(icon: Icon(Icons.enhanced_encryption_rounded, size: 18), text: 'Audit Trail SHA-256'),
          Tab(icon: Icon(Icons.calendar_month_rounded, size: 18), text: 'Supervisi Roster PBM'),
        ],
      ),
    );
  }

  // TAB 1: Inventaris Laboratorium & Ruangan JTIK PNL
  Widget _buildLabManagementTab(bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Inventaris Laboratorium & Ruangan Jurusan TIK', style: AppTheme.sectionTitle(fontSize: 17)),
                Text('Pengawasan ketersediaan ruangan, peminjaman aktif, dan pemeliharaan fasilitas.', style: AppTheme.body(fontSize: 12.5)),
              ],
            ),
            ElevatedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    backgroundColor: AppTheme.primaryBlue,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    content: const Text('Sinkronisasi Status Lab dengan Supabase rooms_keys berhasil.'),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryBlue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              ),
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: const Text('Refresh Lab'),
            ),
          ],
        ),
        const SizedBox(height: 18),

        // Grid 14 Lab
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: isMobile ? 1 : (MediaQuery.of(context).size.width < 1100 ? 2 : 3),
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
            childAspectRatio: 2.1,
          ),
          itemCount: _labs.length,
          itemBuilder: (ctx, idx) {
            final lab = _labs[idx];
            final bool isAvailable = lab['status'] == 'AVAILABLE';
            final bool isInUse = lab['status'] == 'IN_USE';

            return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isInUse ? const Color(0xFFFDE68A) : (isAvailable ? AppTheme.borderLight : const Color(0xFFFECACA)),
                  width: isInUse ? 1.5 : 1.0,
                ),
                boxShadow: AppTheme.cardShadow,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(lab['code'], style: AppTheme.mono(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.primaryBlue)),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: isAvailable
                              ? AppTheme.successLight
                              : isInUse
                                  ? const Color(0xFFFEF3C7)
                                  : const Color(0xFFFEE2E2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          isAvailable ? 'Tersedia' : isInUse ? 'Dipinjam' : 'Maintenance',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: isAvailable ? const Color(0xFF166534) : isInUse ? const Color(0xFFB45309) : const Color(0xFF991B1B),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        lab['name'],
                        style: AppTheme.cardTitle(fontSize: 13.5),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${lab['floor']} • Kapasitas: ${lab['capacity']}',
                        style: AppTheme.label(fontSize: 11, color: AppTheme.textSecondary),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        isInUse ? 'Peminjam: ${lab['borrower']}' : 'Siap Pakai PBM',
                        style: AppTheme.label(fontSize: 11, fontWeight: FontWeight.w600, color: isInUse ? const Color(0xFFB45309) : AppTheme.textMuted),
                      ),
                      Icon(Icons.vpn_key_rounded, size: 16, color: isAvailable ? AppTheme.success : AppTheme.textMuted),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  // TAB 2: Maker-Checker Dual-Control Hub
  Widget _buildMakerCheckerHubTab(bool isMobile) {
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
                  Text('Pusat Pengawasan Maker-Checker (Four-Eyes Rule)', style: AppTheme.sectionTitle(fontSize: 17)),
                  Text('Verifikasi berjenjang Petugas 1 (Maker/Berkas) & Petugas 2 (Checker/Kunci Fisik).', style: AppTheme.body(fontSize: 12.5)),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFBFDBFE)),
                ),
                child: const Text('Kajur Executive Authority', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppTheme.primaryBlue)),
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
                        const Icon(Icons.assignment_turned_in_rounded, color: AppTheme.success, size: 20),
                        const SizedBox(width: 8),
                        Text('Kode Permintaan: LOAN-PNL-20261128-001', style: AppTheme.cardTitle(fontSize: 14)),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(color: AppTheme.successLight, borderRadius: BorderRadius.circular(8)),
                      child: const Text('ACTIVE_IN_USE', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF166534))),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text('Ruangan: TIK.204 - Lab Rekayasa Perangkat Lunak', style: AppTheme.label(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
                Text('Peminjam: rival (NIM: 2022903430028 • TRKJ)', style: AppTheme.label(fontSize: 12, color: AppTheme.textSecondary)),
                Text('Tujuan: Praktikum Mandiri Mahasiswa & Pengembangan Skripsi RPL', style: AppTheme.label(fontSize: 12, color: AppTheme.textSecondary)),
                const SizedBox(height: 14),

                // Maker & Checker badges
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppTheme.borderLight)),
                        child: Row(
                          children: [
                            const Icon(Icons.check_circle_rounded, color: AppTheme.success, size: 16),
                            const SizedBox(width: 6),
                            Expanded(child: Text('Maker: Petugas 1 (Terverifikasi)', style: AppTheme.label(fontSize: 11.5, fontWeight: FontWeight.w600))),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppTheme.borderLight)),
                        child: Row(
                          children: [
                            const Icon(Icons.check_circle_rounded, color: AppTheme.success, size: 16),
                            const SizedBox(width: 6),
                            Expanded(child: Text('Checker: Petugas 2 (Disahkan)', style: AppTheme.label(fontSize: 11.5, fontWeight: FontWeight.w600))),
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
                          SnackBar(
                            backgroundColor: AppTheme.primaryBlue,
                            content: const Text('Executive Override: Status peminjaman berhasil divalidasi oleh Ketua Jurusan.'),
                          ),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppTheme.primaryBlue),
                        foregroundColor: AppTheme.primaryBlue,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      icon: const Icon(Icons.admin_panel_settings_rounded, size: 16),
                      label: const Text('Otorisasi Darurat Kajur (Override)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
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

  // TAB 3: Audit Trail SHA-256 Ledger
  Widget _buildAuditLedgerTab(bool isMobile) {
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
                  Text('Rantai Blok Audit Trail Kriptografis (SHA-256)', style: AppTheme.sectionTitle(fontSize: 17)),
                  Text('Ledger anti-manipulasi yang merantai setiap mutasi peminjaman kunci.', style: AppTheme.body(fontSize: 12.5)),
                ],
              ),
              ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      backgroundColor: AppTheme.success,
                      behavior: SnackBarBehavior.floating,
                      content: Row(
                        children: const [
                          Icon(Icons.verified_rounded, color: Colors.white),
                          SizedBox(width: 10),
                          Text('Seluruh 5 Blok Hash Audit Trail Valid & Terverifikasi Utuh!'),
                        ],
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.success,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                ),
                icon: const Icon(Icons.check_circle_outline_rounded, size: 16),
                label: const Text('Verifikasi Integritas Rantai Blok'),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Divider(height: 1, color: AppTheme.borderLight),
          const SizedBox(height: 16),

          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _auditBlocks.length,
            separatorBuilder: (ctx, idx) => Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: const Icon(Icons.link_rounded, color: AppTheme.primaryBlue, size: 20),
              ),
            ),
            itemBuilder: (ctx, idx) {
              final b = _auditBlocks[idx];
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Block #${b['index']} • ${b['action']}', style: AppTheme.cardTitle(fontSize: 13.5)),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(color: AppTheme.successLight, borderRadius: BorderRadius.circular(6)),
                          child: Text(b['status'], style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Color(0xFF166534))),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text('Waktu: ${b['timestamp']} • Aktor: ${b['actor']}', style: AppTheme.label(fontSize: 11.5, color: AppTheme.textSecondary)),
                    const SizedBox(height: 6),
                    Text('Current Hash: ${b['currentHash']}', style: AppTheme.mono(fontSize: 10.5, color: AppTheme.primaryBlue)),
                    Text('Prev Hash:    ${b['prevHash']}', style: AppTheme.mono(fontSize: 10.5, color: AppTheme.textMuted)),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // TAB 4: Roster Digital Supervisi
  Widget _buildRosterSupervisionTab(bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Supervisi Roster Digital PBM Gasal 2026/2027', style: AppTheme.sectionTitle(fontSize: 17)),
                Text('Pemantauan jadwal perkuliahan 4 Program Studi (TRKJ, TRM, TRPL, TI) terhubung kunci lab.', style: AppTheme.body(fontSize: 12.5)),
              ],
            ),
          ],
        ),
        const SizedBox(height: 18),
        RosterDigitalWidget(
          onBorrowKey: (roomCode) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                backgroundColor: AppTheme.primaryBlue,
                content: Text('Kajur Command: Membuka data penggunaan kunci ruangan $roomCode.'),
              ),
            );
          },
          userProdi: null,
          lockUserProdi: false,
        ),
      ],
    );
  }
}
