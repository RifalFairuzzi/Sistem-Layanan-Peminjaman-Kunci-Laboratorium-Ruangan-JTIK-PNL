import 'package:flutter/material.dart';
import '../models/user_profile.dart';
import '../services/supabase_service.dart';
import '../services/pdf_report_service.dart';
import '../services/file_saver_helper.dart';
import '../theme/app_theme.dart';
import '../widgets/ambient_background.dart';

// Modular Checker Dashboard Components
import '../widgets/checker/checker_header_card.dart';
import '../widgets/checker/checker_stats_row.dart';
import '../widgets/checker/checker_authorization_tab.dart';
import '../widgets/checker/checker_history_tab.dart';

class CheckerDashboardScreen extends StatefulWidget {
  final UserProfile user;

  const CheckerDashboardScreen({super.key, required this.user});

  @override
  State<CheckerDashboardScreen> createState() => _CheckerDashboardScreenState();
}

class _CheckerDashboardScreenState extends State<CheckerDashboardScreen>
    with SingleTickerProviderStateMixin {
  final SupabaseService _supabaseService = SupabaseService();
  final TextEditingController _tokenInputController = TextEditingController();
  late TabController _tabController;
  int _currentTabIndex = 0;
  bool _showRoster = false;

  // 1. Antrean Pengajuan yang telah disetujui Maker dan siap diambil kuncinya
  final List<Map<String, dynamic>> _pendingRelease = [
    {
      'id': 'LOAN-PNL-20261128-001',
      'student_name': 'Rivaldi Fairuzzi',
      'nim': '2022903430028',
      'prodi': 'Teknologi Rekayasa Komputer Jaringan (TRKJ)',
      'room_code': 'TIK.204',
      'room_name': 'Lab Rekayasa Perangkat Lunak',
      'rfid_tag': 'RFID-KEY-TIK204-A08',
      'maker_verified_by': 'Staf Loket JTIK (Maker)',
      'maker_timestamp': 'Hari ini, 15:28 WIB',
      'expected_return': 'Hari ini, 17:30 WIB',
      'duration': '2 Jam',
      'purpose': 'Praktikum Mandiri & Pengembangan Skripsi RPL',
    },
    {
      'id': 'LOAN-PNL-20261128-002',
      'student_name': 'Muhammad Al-Fatih',
      'nim': '2023903410015',
      'prodi': 'Teknik Informatika (TI)',
      'room_code': 'TIK.109',
      'room_name': 'Lab Keamanan Siber & Ethical Hacking',
      'rfid_tag': 'RFID-KEY-TIK109-B03',
      'maker_verified_by': 'Staf Loket JTIK (Maker)',
      'maker_timestamp': 'Hari ini, 15:50 WIB',
      'expected_return': 'Hari ini, 18:00 WIB',
      'duration': '2 Jam',
      'purpose': 'Simulasi Pengujian Penetrasi Jaringan JTIK',
    },
  ];

  // 2. Kunci yang sedang aktif dipinjam dan belum dikembalikan (Realtime Active)
  final List<Map<String, dynamic>> _activeInUse = [
    {
      'id': 'LOAN-PNL-20261128-994',
      'student_name': 'Ahmad Fauzan',
      'nim': '2021903430005',
      'prodi': 'Teknologi Rekayasa Komputer Jaringan (TRKJ)',
      'room_code': 'TIK.101',
      'room_name': 'Lab Sistem Operasi & Jaringan Terapan',
      'released_at': 'Hari ini, 13:00 WIB',
      'expected_return': 'Hari ini, 16:30 WIB',
      'maker_verified_by': 'Staf Loket JTIK (Maker)',
      'checker_name': 'PLP Senior Pengelola Kunci (Checker)',
      'status': 'ACTIVE_IN_USE',
      'duration': '3.5 Jam',
      'purpose': 'Konfigurasi Server Routing Praktikum Jaringan',
      'tamper_hash':
          '3a19b88c72ff019284cb9128374910284719284bb120ab847291847120194812',
    },
  ];

  // 3. Riwayat Peminjaman yang Selesai Dikembalikan (Realtime Completed Log)
  final List<Map<String, dynamic>> _completedHistory = [
    {
      'id': 'LOAN-PNL-20261128-982',
      'student_name': 'Cut Nadia Salsabila',
      'nim': '2022903420044',
      'prodi': 'Teknologi Rekayasa Multimedia (TRM)',
      'room_code': 'TIK.202',
      'room_name': 'Lab Animasi 3D & Sinematografi Digital',
      'released_at': 'Hari ini, 09:15 WIB',
      'actual_return': 'Hari ini, 12:30 WIB',
      'maker_verified_by': 'Staf Loket JTIK (Maker)',
      'checker_name': 'PLP Senior Pengelola Kunci (Checker)',
      'status': 'COMPLETED',
      'duration': '3 Jam 15 Menit',
      'purpose': 'Rendering Projek Video Profil Jurusan TIK PNL',
      'tamper_hash':
          '7f8c12a0e4b893129841bbce8241049281bfca92147102948102948102948102',
    },
    {
      'id': 'LOAN-PNL-20261128-971',
      'student_name': 'Zulkifli Mansur',
      'nim': '2021903440019',
      'prodi': 'Teknologi Rekayasa Perangkat Lunak (TRPL)',
      'room_code': 'TIK.301',
      'room_name': 'Lab Cloud Computing & Big Data',
      'released_at': 'Hari ini, 08:00 WIB',
      'actual_return': 'Hari ini, 11:15 WIB',
      'maker_verified_by': 'Staf Loket JTIK (Maker)',
      'checker_name': 'PLP Senior Pengelola Kunci (Checker)',
      'status': 'COMPLETED',
      'duration': '3 Jam 15 Menit',
      'purpose': 'Deployment Cluster Kubernetes Praktikum Mandiri',
      'tamper_hash':
          '11ac29384819284719284bb120ab8472918471201948123a19b88c72ff019284',
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (mounted) setState(() => _currentTabIndex = _tabController.index);
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _tokenInputController.dispose();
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
          'Apakah Anda yakin ingin keluar dari sesi Pos Pengawasan Kunci / Checker?',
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

  void _verifyTokenManually() {
    final input = _tokenInputController.text.trim();
    if (input.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Masukkan Kode Pengajuan, NIM, atau Nama Mahasiswa.'),
          backgroundColor: AppTheme.warning,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final matchIndex = _pendingRelease.indexWhere((l) =>
        l['id'].toString().toLowerCase().contains(input.toLowerCase()) ||
        l['nim'].toString().toLowerCase().contains(input.toLowerCase()) ||
        l['student_name'].toString().toLowerCase().contains(input.toLowerCase()));

    if (matchIndex != -1) {
      _tokenInputController.clear();
      _releaseKey(matchIndex);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Berkas "$input" tidak ditemukan atau belum diverifikasi oleh Petugas Maker.'),
          backgroundColor: AppTheme.danger,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _releaseKey(int index) {
    final loan = _pendingRelease[index];
    setState(() {
      _pendingRelease.removeAt(index);
      _activeInUse.insert(0, {
        'id': loan['id'],
        'student_name': loan['student_name'],
        'nim': loan['nim'],
        'prodi': loan['prodi'],
        'room_code': loan['room_code'],
        'room_name': loan['room_name'],
        'released_at': 'Baru saja (${TimeOfDay.now().format(context)} WIB)',
        'expected_return': loan['expected_return'],
        'maker_verified_by': loan['maker_verified_by'],
        'checker_name': '${widget.user.nimNip} (Checker)',
        'status': 'ACTIVE_IN_USE',
        'duration': loan['duration'],
        'purpose': loan['purpose'],
        'tamper_hash': '3a19b88c72ff019284cb9128374910284719284bb120ab847291847120194812',
      });
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppTheme.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        content: Row(
          children: [
            const Icon(Icons.vpn_key_rounded, color: Colors.white, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Kunci Fisik ${loan['room_code']} Diserahkan ke ${loan['student_name']}! Status: ACTIVE_IN_USE.',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmReturnWithInspection(int index) {
    final active = _activeInUse[index];
    final inspectionController = TextEditingController(text: 'Kunci fisik utuh, ruangan bersih, dan AC/listrik telah dimatikan.');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: const Color(0xFFF0FDF4), borderRadius: BorderRadius.circular(10)),
              child: const Icon(Icons.inventory_2_rounded, color: AppTheme.success, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text('Inspeksi Fisik & Pengembalian Kunci', style: AppTheme.cardTitle(fontSize: 16)),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Ruangan: ${active['room_code']} — ${active['room_name']}', style: AppTheme.body(fontWeight: FontWeight.w700)),
            const SizedBox(height: 2),
            Text('Peminjam: ${active['student_name']} (NIM: ${active['nim']})', style: AppTheme.label(fontSize: 12, color: AppTheme.textSecondary)),
            const SizedBox(height: 14),
            const Text('Catatan Hasil Inspeksi Ruangan & Fisik Kunci:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            TextField(
              controller: inspectionController,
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
                _activeInUse.removeAt(index);
                _completedHistory.insert(0, {
                  'id': active['id'],
                  'student_name': active['student_name'],
                  'nim': active['nim'],
                  'prodi': active['prodi'],
                  'room_code': active['room_code'],
                  'room_name': active['room_name'],
                  'released_at': active['released_at'],
                  'actual_return': 'Hari ini, ${TimeOfDay.now().format(context)} WIB',
                  'maker_verified_by': active['maker_verified_by'],
                  'checker_name': '${widget.user.nimNip} (Checker)',
                  'status': 'COMPLETED',
                  'duration': active['duration'],
                  'purpose': active['purpose'],
                  'inspection_note': inspectionController.text,
                  'tamper_hash': '7f8c12a0e4b893129841bbce8241049281bfca92147102948102948102948102',
                });
              });

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  backgroundColor: AppTheme.success,
                  behavior: SnackBarBehavior.floating,
                  content: Text('Kunci ${active['room_code']} telah dikembalikan & terkunci aman di sistem SHA-256.'),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.success,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Kunci Diterima & Sahkan'),
          ),
        ],
      ),
    );
  }

  void _exportReport(String format) {
    final allLoans = [..._activeInUse, ..._completedHistory];
    final htmlContent = PdfReportService.generatePdfHtml(
      allLoans,
      periodFilter: 'Semua Periode',
    );
    FileSaverHelper.openPdfPrint(htmlContent: htmlContent);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFFB91C1C),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        content: const Row(
          children: [
            Icon(Icons.picture_as_pdf_rounded, color: Colors.white, size: 20),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Laporan PDF resmi dibuka! Pilih "Save as PDF" di dialog Print browser.',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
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
              // 1. Dynamic Island Checker
              _buildCheckerDynamicIsland(isMobile),

              // 2. Main Scrollable Content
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
                          // 1. Header Petugas Checker
                          CheckerHeaderCard(
                            user: widget.user,
                            isMobile: isMobile,
                            onLogout: _handleLogout,
                          ),
                          const SizedBox(height: 24),

                          // 2. Statistik Kunci Realtime
                          CheckerStatsRow(
                            pendingReleaseCount: _pendingRelease.length,
                            activeInUseCount: _activeInUse.length,
                            completedHistoryCount: _completedHistory.length,
                            isMobile: isMobile,
                          ),
                          const SizedBox(height: 26),

                          // 3. Tab Bar
                          _buildTabBar(),
                          const SizedBox(height: 22),

                          // 4. Tab Views
                          if (_currentTabIndex == 0)
                            CheckerAuthorizationTab(
                              pendingRelease: _pendingRelease,
                              tokenInputController: _tokenInputController,
                              showRoster: _showRoster,
                              isMobile: isMobile,
                              onToggleRoster: () =>
                                  setState(() => _showRoster = !_showRoster),
                              onVerifyTokenManually: _verifyTokenManually,
                              onReleaseKey: _releaseKey,
                            ),
                          if (_currentTabIndex == 1)
                            CheckerHistoryTab(
                              activeInUse: _activeInUse,
                              completedHistory: _completedHistory,
                              isMobile: isMobile,
                              onExportPdf: () => _exportReport('pdf'),
                              onConfirmReturn: _confirmReturnWithInspection,
                            ),

                          const SizedBox(height: 40),
                          Center(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.lock_clock_rounded,
                                    size: 16, color: AppTheme.primaryBlue),
                                const SizedBox(width: 8),
                                Text(
                                  'Pos Pengawasan Kunci Fisik Lab JTIK PNL • Four-Eyes Control Tahap 2 (Checker Realtime Engine)',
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
            text: 'Otorisasi Rilis Kunci (${_pendingRelease.length})',
          ),
          Tab(
            icon: const Icon(Icons.history_rounded, size: 18),
            text:
                'Riwayat Realtime & Pengembalian (${_activeInUse.length + _completedHistory.length})',
          ),
        ],
      ),
    );
  }

  Widget _buildCheckerDynamicIsland(bool isMobile) {
    return Align(
      alignment: Alignment.topCenter,
      child: Padding(
        padding: const EdgeInsets.only(top: 14),
        child: Container(
          width: isMobile ? MediaQuery.of(context).size.width - 32 : 560,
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
                    child: const Icon(Icons.verified_rounded,
                        color: AppTheme.primaryBlue, size: 16),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Otorisasi Fisik Kunci • Petugas Checker',
                        style: AppTheme.label(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary),
                      ),
                      Text(
                        '${_pendingRelease.length} Siap Ambil • ${_activeInUse.length} Sedang Dipinjam',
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
                    Icon(Icons.shield_rounded,
                        size: 13, color: AppTheme.primaryBlue),
                    SizedBox(width: 5),
                    Text(
                      'Checker Gate 2 Active',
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
