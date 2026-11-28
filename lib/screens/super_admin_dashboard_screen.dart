import 'package:flutter/material.dart';
import '../models/user_profile.dart';
import '../services/supabase_service.dart';
import '../theme/app_theme.dart';
import '../widgets/ambient_background.dart';
import 'student_dashboard_screen.dart';

// Modular Super Admin Dashboard Components
import '../widgets/super_admin/super_admin_header_card.dart';
import '../widgets/super_admin/super_admin_stats_row.dart';
import '../widgets/super_admin/super_admin_lab_tab.dart';
import '../widgets/super_admin/super_admin_maker_checker_tab.dart';
import '../widgets/super_admin/super_admin_audit_ledger_tab.dart';
import '../widgets/super_admin/super_admin_roster_tab.dart';

class SuperAdminDashboardScreen extends StatefulWidget {
  final UserProfile user;

  const SuperAdminDashboardScreen({super.key, required this.user});

  @override
  State<SuperAdminDashboardScreen> createState() =>
      _SuperAdminDashboardScreenState();
}

class _SuperAdminDashboardScreenState extends State<SuperAdminDashboardScreen>
    with SingleTickerProviderStateMixin {
  final SupabaseService _supabaseService = SupabaseService();
  late TabController _tabController;
  int _currentTabIndex = 0;

  // Mock list 14 Lab JTIK
  final List<Map<String, dynamic>> _labs = [
    {
      'code': 'TIK.101',
      'name': 'Lab Sistem Operasi & Jaringan Terapan',
      'floor': 'Gedung TIK Lt. 1',
      'status': 'AVAILABLE',
      'capacity': '30 PC'
    },
    {
      'code': 'TIK.102',
      'name': 'Lab Komputasi Cerdas & Pengolahan Citra',
      'floor': 'Gedung TIK Lt. 1',
      'status': 'AVAILABLE',
      'capacity': '32 PC'
    },
    {
      'code': 'TIK.103',
      'name': 'Lab Basis Data & Pemrograman',
      'floor': 'Gedung TIK Lt. 1',
      'status': 'AVAILABLE',
      'capacity': '32 PC'
    },
    {
      'code': 'TIK.104',
      'name': 'Lab Rekayasa Algoritma & Struktur Data',
      'floor': 'Gedung TIK Lt. 1',
      'status': 'AVAILABLE',
      'capacity': '30 PC'
    },
    {
      'code': 'TIK.105',
      'name': 'Lab Software Engineering & Enterprise',
      'floor': 'Gedung TIK Lt. 1',
      'status': 'AVAILABLE',
      'capacity': '32 PC'
    },
    {
      'code': 'TIK.106',
      'name': 'Lab Pemrograman Berorientasi Objek',
      'floor': 'Gedung TIK Lt. 1',
      'status': 'AVAILABLE',
      'capacity': '30 PC'
    },
    {
      'code': 'TIK.107',
      'name': 'Lab Praktik Dasar Jaringan Komputer',
      'floor': 'Gedung TIK Lt. 1',
      'status': 'AVAILABLE',
      'capacity': '28 PC'
    },
    {
      'code': 'TIK.108',
      'name': 'Lab Administrasi Server & Cloud PNL',
      'floor': 'Gedung TIK Lt. 1',
      'status': 'MAINTENANCE',
      'capacity': 'Rack Server'
    },
    {
      'code': 'TIK.109',
      'name': 'Lab Cyber Security & Ethical Hacking',
      'floor': 'Gedung TIK Lt. 1',
      'status': 'AVAILABLE',
      'capacity': '30 PC'
    },
    {
      'code': 'TIK.110',
      'name': 'Lab Jaringan Virtual & Mikrotik Academy',
      'floor': 'Gedung TIK Lt. 1',
      'status': 'AVAILABLE',
      'capacity': '32 PC'
    },
    {
      'code': 'TIK.201',
      'name': 'Lab Multimedia Interaktif & Game Dev',
      'floor': 'Gedung TIK Lt. 2',
      'status': 'AVAILABLE',
      'capacity': '32 PC'
    },
    {
      'code': 'TIK.202',
      'name': 'Lab Animasi 3D & Sinematografi Digital',
      'floor': 'Gedung TIK Lt. 2',
      'status': 'AVAILABLE',
      'capacity': '30 PC'
    },
    {
      'code': 'TIK.204',
      'name': 'Lab Rekayasa Perangkat Lunak & Mobile',
      'floor': 'Gedung TIK Lt. 2',
      'status': 'IN_USE',
      'borrower': 'rival (TRKJ)',
      'capacity': '32 PC'
    },
    {
      'code': 'TDC.308',
      'name': 'Studio Desain Komunikasi Visual & Kreatif',
      'floor': 'Gedung TIK Lt. 3',
      'status': 'AVAILABLE',
      'capacity': '28 Mac'
    },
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
      'prevHash':
          '0000000000000000000000000000000000000000000000000000000000000000',
      'currentHash':
          '9f83bbca9248710294871bcde9124719284bbca9128471928410294812491204',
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
                          // 1. Kartu Identitas Ketua Jurusan (Kajur TIK)
                          SuperAdminHeaderCard(
                            user: widget.user,
                            isMobile: isMobile,
                            onSwitchToStudent: _switchViewToStudent,
                            onLogout: _handleLogout,
                          ),
                          const SizedBox(height: 24),

                          // 2. Ringkasan Statistik Eksekutif
                          SuperAdminStatsRow(isMobile: isMobile),
                          const SizedBox(height: 28),

                          // 3. Tab Navigasi Pengawasan
                          _buildTabBar(),
                          const SizedBox(height: 24),

                          // 4. Isi Tab Terpilih
                          if (_currentTabIndex == 0)
                            SuperAdminLabTab(labs: _labs, isMobile: isMobile),
                          if (_currentTabIndex == 1)
                            SuperAdminMakerCheckerTab(isMobile: isMobile),
                          if (_currentTabIndex == 2)
                            SuperAdminAuditLedgerTab(
                              auditBlocks: _auditBlocks,
                              isMobile: isMobile,
                            ),
                          if (_currentTabIndex == 3)
                            SuperAdminRosterTab(isMobile: isMobile),

                          const SizedBox(height: 50),
                          Center(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.shield_rounded,
                                    size: 16, color: AppTheme.primaryBlue),
                                const SizedBox(width: 8),
                                Text(
                                  'Pusat Kendali Eksekutif JTIK PNL • Didukung Enkripsi Supabase TLS 1.3 & RLS Aktif',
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
                    child: const Icon(Icons.security_rounded,
                        color: AppTheme.primaryBlue, size: 16),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Kajur Executive Command Center',
                        style: AppTheme.label(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary),
                      ),
                      Text(
                        'Jurusan TIK PNL • 40+ Fasilitas Terhubung • TLS 1.3 Active',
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
        unselectedLabelStyle:
            const TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
        tabs: const [
          Tab(
              icon: Icon(Icons.meeting_room_rounded, size: 18),
              text: 'Inventaris Lab & Kunci'),
          Tab(
              icon: Icon(Icons.how_to_reg_rounded, size: 18),
              text: 'Maker-Checker Approval'),
          Tab(
              icon: Icon(Icons.enhanced_encryption_rounded, size: 18),
              text: 'Audit Trail SHA-256'),
          Tab(
              icon: Icon(Icons.calendar_month_rounded, size: 18),
              text: 'Supervisi Roster PBM'),
        ],
      ),
    );
  }
}
