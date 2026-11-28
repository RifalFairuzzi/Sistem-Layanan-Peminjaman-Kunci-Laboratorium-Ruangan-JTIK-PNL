import 'package:flutter/material.dart';
import '../models/user_profile.dart';
import '../services/supabase_service.dart';
import '../services/pdf_report_service.dart';
import '../services/file_saver_helper.dart';
import '../theme/app_theme.dart';
import '../widgets/ambient_background.dart';
import '../widgets/roster_digital_widget.dart';

class CheckerDashboardScreen extends StatefulWidget {
  final UserProfile user;

  const CheckerDashboardScreen({super.key, required this.user});

  @override
  State<CheckerDashboardScreen> createState() => _CheckerDashboardScreenState();
}

class _CheckerDashboardScreenState extends State<CheckerDashboardScreen> with SingleTickerProviderStateMixin {
  final SupabaseService _supabaseService = SupabaseService();
  final TextEditingController _tokenInputController = TextEditingController();
  late TabController _tabController;
  int _currentTabIndex = 0;
  bool _showRoster = false;
  final String _selectedPeriodFilter = 'Semua Periode';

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
      'tamper_hash': '3a19b88c72ff019284cb9128374910284719284bb120ab847291847120194812',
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
      'tamper_hash': '7f8c12a0e4b893129841bbce8241049281bfca92147102948102948102948102',
    },
    {
      'id': 'LOAN-PNL-20261128-971',
      'student_name': 'Zulkifli Mansur',
      'nim': '2021903440019',
      'prodi': 'Teknologi Rekayasa Perangkat Lunak (TRPL)',
      'room_code': 'TIK.105',
      'room_name': 'Lab Software Engineering & Enterprise',
      'released_at': 'Kemarin, 14:00 WIB',
      'actual_return': 'Kemarin, 17:00 WIB',
      'maker_verified_by': 'Staf Loket JTIK (Maker)',
      'checker_name': 'PLP Senior Pengelola Kunci (Checker)',
      'status': 'COMPLETED',
      'duration': '3 Jam',
      'purpose': 'Deployment Server Aplikasi Web Skripsi',
      'tamper_hash': 'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855',
    },
    {
      'id': 'LOAN-PNL-20261127-955',
      'student_name': 'Teuku Raihan',
      'nim': '2023903410088',
      'prodi': 'Teknik Informatika (TI)',
      'room_code': 'TIK.106',
      'room_name': 'Lab Pemrograman Berorientasi Objek',
      'released_at': '27 Nov 2026, 10:00 WIB',
      'actual_return': '27 Nov 2026, 12:00 WIB',
      'maker_verified_by': 'Staf Loket JTIK (Maker)',
      'checker_name': 'PLP Senior Pengelola Kunci (Checker)',
      'status': 'COMPLETED',
      'duration': '2 Jam',
      'purpose': 'Praktikum Pengganti PBO Kelas 1-A TI',
      'tamper_hash': '4cb9128374910284719284bb120ab8472918471201948123a19b88c72ff01928',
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
    _tokenInputController.dispose();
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
          'Apakah Anda yakin ingin keluar dari sesi Petugas Checker / Pengelola Lemari Kunci?',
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

  // 1. Rilis Kunci Fisik (Maker Verified -> Active In-Use)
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
        'checker_name': widget.user.fullName,
        'status': 'ACTIVE_IN_USE',
        'duration': loan['duration'],
        'purpose': loan['purpose'],
        'tamper_hash': 'd580d6fe614c4be4923de1d49fd5e5ed89c72e319bf834...',
      });
    });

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
                'Kunci ${loan['room_code']} Diserahkan ke ${loan['student_name']}! Status Aktif Realtime & Tercatat di Audit Ledger.',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 2. Alur Pengembalian Realtime dengan Dialog Inspeksi Fisik
  void _confirmReturnWithInspection(int index) {
    final loan = _activeInUse[index];
    bool isKeyIntact = true;
    bool isRoomSecured = true;
    final notesController = TextEditingController(text: 'Kondisi kunci dan fasilitas laboratorium dalam keadaan baik.');

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) => AlertDialog(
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Inspeksi Pengembalian Kunci', style: AppTheme.cardTitle(fontSize: 16)),
                    Text('${loan['room_code']} - ${loan['room_name']}', style: AppTheme.label(fontSize: 11.5, color: AppTheme.textSecondary)),
                  ],
                ),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Peminjam: ${loan['student_name']} (NIM: ${loan['nim']})', style: AppTheme.body(fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 14),
                const Divider(height: 1, color: AppTheme.borderLight),
                const SizedBox(height: 14),

                // Checklist 1: Fisik Kunci
                CheckboxListTile(
                  value: isKeyIntact,
                  activeColor: AppTheme.success,
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Fisik Kunci & Tag RFID Utuh', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  subtitle: const Text('Periksa kondisi fisik kunci sebelum disimpan', style: TextStyle(fontSize: 11.5, color: AppTheme.textSecondary)),
                  onChanged: (val) => setDlgState(() => isKeyIntact = val ?? true),
                ),

                // Checklist 2: Ruangan Lab
                CheckboxListTile(
                  value: isRoomSecured,
                  activeColor: AppTheme.success,
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Ruangan Lab Terkunci & Listrik/AC Padam', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  subtitle: const Text('Sesuai SOP efisiensi energi & keamanan JTIK PNL', style: TextStyle(fontSize: 11.5, color: AppTheme.textSecondary)),
                  onChanged: (val) => setDlgState(() => isRoomSecured = val ?? true),
                ),

                const SizedBox(height: 12),
                const Text('Catatan Kondisi Akhir Pengembalian:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                TextField(
                  controller: notesController,
                  maxLines: 2,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: AppTheme.surfaceMuted,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppTheme.borderLight)),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text('Batal', style: AppTheme.label(color: AppTheme.textSecondary)),
            ),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.of(ctx).pop();
                setState(() {
                  _activeInUse.removeAt(index);
                  _completedHistory.insert(0, {
                    'id': loan['id'],
                    'student_name': loan['student_name'],
                    'nim': loan['nim'],
                    'prodi': loan['prodi'] ?? 'JTIK PNL',
                    'room_code': loan['room_code'],
                    'room_name': loan['room_name'],
                    'released_at': loan['released_at'],
                    'actual_return': 'Hari ini, ${TimeOfDay.now().format(context)} WIB',
                    'maker_verified_by': loan['maker_verified_by'],
                    'checker_name': widget.user.fullName,
                    'status': 'COMPLETED',
                    'duration': loan['duration'] ?? '2 Jam',
                    'purpose': loan['purpose'] ?? 'Praktikum Terjadwal',
                    'tamper_hash': '7f8c12a0e4b893129841bbce8241049281bfca92147102948102948102948102',
                  });
                });

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    backgroundColor: AppTheme.success,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    content: Row(
                      children: [
                        const Icon(Icons.verified_rounded, color: Colors.white, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Kunci ${loan['room_code']} Berhasil Dikembalikan! Status COMPLETED & Kunci Tersedia Kembali.',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.success,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              icon: const Icon(Icons.check_rounded, size: 16),
              label: const Text('Sahkan Pengembalian (Realtime)', style: TextStyle(fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ),
    );
  }

  // 3. Verifikasi & Otorisasi Berkas Manual
  void _verifyTokenManually() {
    final query = _tokenInputController.text.trim().toLowerCase();
    if (query.isEmpty) return;

    final foundIndex = _pendingRelease.indexWhere((e) {
      final id = (e['id'] ?? '').toString().toLowerCase();
      final name = (e['student_name'] ?? '').toString().toLowerCase();
      final nim = (e['nim'] ?? '').toString().toLowerCase();
      return id.contains(query) || name.contains(query) || nim.contains(query);
    });

    if (foundIndex != -1) {
      _releaseKey(foundIndex);
      _tokenInputController.clear();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppTheme.danger,
          behavior: SnackBarBehavior.floating,
          content: Text('Berkas peminjaman "$query" tidak ditemukan atau belum disetujui Petugas Maker.'),
        ),
      );
    }
  }

  // 4. Ekspor Laporan PDF Resmi (tab baru → Print dialog → Save as PDF)
  void _exportReport(String format) {
    final allLoans = [..._activeInUse, ..._completedHistory];
    final htmlContent = PdfReportService.generatePdfHtml(
      allLoans,
      periodFilter: _selectedPeriodFilter,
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
                'Halaman cetak terbuka di tab baru. Pilih "Save as PDF" → Landscape → A4.',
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
              // Dynamic Island
              _buildCheckerDynamicIsland(isMobile),

              // Main Content
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 36, vertical: 20),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1140),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Header Petugas Checker
                          _buildCheckerHeaderCard(isMobile),

                          const SizedBox(height: 24),

                          // Statistik Kunci Realtime
                          _buildCheckerStats(isMobile),

                          const SizedBox(height: 26),

                          // Tab Navigasi: Otorisasi Fisik vs Riwayat Realtime & Pengembalian
                          _buildTabBar(),

                          const SizedBox(height: 22),

                          // Isi Tab Terpilih
                          if (_currentTabIndex == 0) _buildAuthorizationTab(isMobile),
                          if (_currentTabIndex == 1) _buildRealtimeHistoryTab(isMobile),

                          const SizedBox(height: 40),
                          Center(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.lock_clock_rounded, size: 16, color: AppTheme.primaryBlue),
                                const SizedBox(width: 8),
                                Text(
                                  'Pos Pengawasan Kunci Fisik Lab JTIK PNL • Four-Eyes Control Tahap 2 (Checker Realtime Engine)',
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
            text: 'Otorisasi Rilis Kunci (${_pendingRelease.length})',
          ),
          Tab(
            icon: const Icon(Icons.history_rounded, size: 18),
            text: 'Riwayat Realtime & Pengembalian (${_activeInUse.length + _completedHistory.length})',
          ),
        ],
      ),
    );
  }

  // TAB 1: Otorisasi & Scanner Kunci Fisik
  Widget _buildAuthorizationTab(bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildQrScanInputBox(isMobile),
        const SizedBox(height: 26),
        if (isMobile)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Antrean Otorisasi Penyerahan Kunci Fisik', style: AppTheme.sectionTitle(fontSize: 18)),
              Text('Berkas telah lolos verifikasi Petugas Loket (Maker). Siap serahkan fisik kunci.', style: AppTheme.body(fontSize: 13)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => setState(() => _showRoster = !_showRoster),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _showRoster ? AppTheme.surfaceMuted : AppTheme.primaryBlue,
                        foregroundColor: _showRoster ? AppTheme.textPrimary : Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                      ),
                      icon: Icon(_showRoster ? Icons.close_rounded : Icons.calendar_month_rounded, size: 16),
                      label: Text(_showRoster ? 'Tutup Roster' : 'Cek Roster PBM & Okupansi', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(color: const Color(0xFFEFF6FF), borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFBFDBFE))),
                    child: Text('${_pendingRelease.length} Menunggu', style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppTheme.primaryBlue)),
                  ),
                ],
              ),
            ],
          )
        else
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Antrean Otorisasi Penyerahan Kunci Fisik', style: AppTheme.sectionTitle(fontSize: 18)),
                  Text('Berkas telah lolos verifikasi Petugas Loket (Maker). Siap serahkan fisik kunci.', style: AppTheme.body(fontSize: 13)),
                ],
              ),
              Row(
                children: [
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
                    label: Text(_showRoster ? 'Tutup Roster' : 'Cek Roster PBM & Okupansi', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                    decoration: BoxDecoration(color: const Color(0xFFEFF6FF), borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFBFDBFE))),
                    child: Text('${_pendingRelease.length} Kunci Menunggu', style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppTheme.primaryBlue)),
                  ),
                ],
              ),
            ],
          ),

        if (_showRoster) ...[
          const SizedBox(height: 18),
          RosterDigitalWidget(
            onBorrowKey: (item) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Kunci ruangan ${item.room} dipantau pada pos Checker.'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            userProdi: null,
            lockUserProdi: false,
          ),
          const SizedBox(height: 18),
        ],
        const SizedBox(height: 16),
        if (_pendingRelease.isEmpty)
          _buildEmptyReleaseState()
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _pendingRelease.length,
            separatorBuilder: (ctx, idx) => const SizedBox(height: 14),
            itemBuilder: (ctx, idx) => _buildReleaseCard(_pendingRelease[idx], idx, isMobile),
          ),
      ],
    );
  }

  // TAB 2: Riwayat Realtime, Pengembalian, dan Tombol Generate Excel
  Widget _buildRealtimeHistoryTab(bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Action Bar Laporan PDF Resmi
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFFCA5A5), width: 1.3),
            boxShadow: AppTheme.cardShadow,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: const Color(0xFFFEF2F2), borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.picture_as_pdf_rounded, color: Color(0xFFB91C1C), size: 24),
                  ),
                  const SizedBox(width: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Laporan Rekapitulasi Peminjaman & Pengembalian Kunci', style: AppTheme.cardTitle(fontSize: 15)),
                      Text('KOP Resmi JTIK PNL · Logo PNL · Lembar Pengesahan 3 Pihak · SHA-256 Audit.', style: AppTheme.body(fontSize: 12)),
                    ],
                  ),
                ],
              ),
              // ── Tombol Cetak PDF ──────────────────────────────────────────
              ElevatedButton.icon(
                onPressed: () => _exportReport('pdf'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFB91C1C),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 2,
                ),
                icon: const Icon(Icons.print_rounded, size: 18),
                label: const Text('Cetak Laporan PDF', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
              ),
              // ─────────────────────────────────────────────────────────────
            ],
          ),
        ),

        const SizedBox(height: 26),

        // Sub-Section A: Kunci Aktif yang Belum Dikembalikan
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Kunci Sedang Aktif di Laboratorium (${_activeInUse.length})', style: AppTheme.sectionTitle(fontSize: 17)),
                Text('Klik "Konfirmasi Pengembalian" saat mahasiswa mengembalikan fisik kunci ke lemari.', style: AppTheme.body(fontSize: 12.5)),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: const Color(0xFFFEF3C7), borderRadius: BorderRadius.circular(12)),
              child: const Text('Realtime Live Tracking', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFFB45309))),
            ),
          ],
        ),
        const SizedBox(height: 14),

        if (_activeInUse.isEmpty)
          _buildEmptyActiveState()
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _activeInUse.length,
            separatorBuilder: (ctx, idx) => const SizedBox(height: 12),
            itemBuilder: (ctx, idx) => _buildActiveCard(_activeInUse[idx], idx, isMobile),
          ),

        const SizedBox(height: 32),

        // Sub-Section B: Riwayat Selesai (Completed Log)
        Text('Riwayat Peminjaman Selesai Dikembalikan (${_completedHistory.length})', style: AppTheme.sectionTitle(fontSize: 17)),
        Text('Telah melalui verifikasi Maker & Checker serta terkunci di SHA-256 Ledger.', style: AppTheme.body(fontSize: 12.5)),
        const SizedBox(height: 14),

        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _completedHistory.length,
          separatorBuilder: (ctx, idx) => const SizedBox(height: 12),
          itemBuilder: (ctx, idx) => _buildCompletedCard(_completedHistory[idx], isMobile),
        ),
      ],
    );
  }

  Widget _buildCompletedCard(Map<String, dynamic> item, bool isMobile) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 14 : 18),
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
              Row(
                children: [
                  const Icon(Icons.verified_rounded, color: AppTheme.success, size: 20),
                  const SizedBox(width: 10),
                  Text('${item['room_code']} - ${item['room_name']}', style: AppTheme.cardTitle(fontSize: 14)),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: AppTheme.successLight, borderRadius: BorderRadius.circular(6)),
                child: const Text('COMPLETED', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: Color(0xFF166534))),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text('Peminjam: ${item['student_name']} (NIM: ${item['nim']})', style: AppTheme.label(fontSize: 12, color: AppTheme.textPrimary)),
              ),
              Text('Durasi: ${item['duration']}', style: AppTheme.label(fontSize: 11.5, color: AppTheme.textSecondary)),
            ],
          ),
          const SizedBox(height: 4),
          Text('Waktu Pinjam: ${item['released_at']} • Kembali: ${item['actual_return']}', style: AppTheme.label(fontSize: 11.5, color: AppTheme.textMuted)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(8)),
            child: Row(
              children: [
                const Icon(Icons.link_rounded, size: 14, color: AppTheme.primaryBlue),
                const SizedBox(width: 6),
                Text('SHA-256 Audit Hash: ', style: AppTheme.label(fontSize: 11, color: AppTheme.textSecondary)),
                Expanded(
                  child: Text(
                    item['tamper_hash'] != null ? '${item['tamper_hash'].substring(0, 24)}...' : 'e3b0c442...',
                    style: AppTheme.mono(fontSize: 11, color: AppTheme.primaryBlue),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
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
                    decoration: const BoxDecoration(color: Color(0xFFEFF6FF), shape: BoxShape.circle),
                    child: const Icon(Icons.vpn_key_rounded, color: AppTheme.primaryBlue, size: 16),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Pengelola Lemari Kunci • Petugas Checker', style: AppTheme.label(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
                      Text('${_pendingRelease.length} Kunci Menunggu Otorisasi • ${_activeInUse.length} Aktif Realtime', style: AppTheme.label(fontSize: 10.5, color: AppTheme.textSecondary)),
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
                    Container(width: 6, height: 6, decoration: const BoxDecoration(color: AppTheme.success, shape: BoxShape.circle)),
                    const SizedBox(width: 6),
                    const Text('Checker Stage 2 Active', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF166534))),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCheckerHeaderCard(bool isMobile) {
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
              gradient: const LinearGradient(colors: [Color(0xFF0284C7), Color(0xFF0369A1)]),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: const Color(0xFF0284C7).withValues(alpha: 0.25), blurRadius: 14, offset: const Offset(0, 5)),
              ],
            ),
            child: const Center(
              child: Icon(Icons.key_rounded, size: 30, color: Colors.white),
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
                        color: const Color(0xFFF0FDF4),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFFA7F3D0)),
                      ),
                      child: const Text(
                        'Petugas 2 (Checker / PLP)',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF166534)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  'ID Checker: ${widget.user.nimNip} • Pranata Laboratorium Pendidikan (PLP) JTIK PNL',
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

  Widget _buildCheckerStats(bool isMobile) {
    final stats = [
      {'title': 'Siap Otorisasi Rilis', 'value': '${_pendingRelease.length} Kunci', 'sub': 'Sudah Di-ACC Maker', 'icon': Icons.vpn_key_rounded, 'color': AppTheme.primaryBlue},
      {'title': 'Kunci Sedang Digunakan', 'value': '${_activeInUse.length} Lab', 'sub': 'Aktif di Gedung TIK', 'icon': Icons.lock_clock_rounded, 'color': const Color(0xFFD97706)},
      {'title': 'Selesai Dikembalikan', 'value': '${_completedHistory.length} Kunci', 'sub': 'Audit Locked SHA-256', 'icon': Icons.inventory_2_rounded, 'color': AppTheme.success},
      {'title': 'Total Kunci Terdaftar', 'value': '41 Ruangan', 'sub': 'RFID Tagged & Siap', 'icon': Icons.key_rounded, 'color': AppTheme.skyBlue},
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

  Widget _buildQrScanInputBox(bool isMobile) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 18 : 22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF93C5FD), width: 1.4),
        boxShadow: AppTheme.islandShadow,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: const Color(0xFFEFF6FF), borderRadius: BorderRadius.circular(14)),
            child: const Icon(Icons.person_search_rounded, color: AppTheme.primaryBlue, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Pencarian Berkas & Otorisasi Kunci Fisik', style: AppTheme.cardTitle(fontSize: 14)),
                const SizedBox(height: 4),
                TextField(
                  controller: _tokenInputController,
                  decoration: InputDecoration(
                    hintText: 'Ketik Kode Pengajuan, NIM, atau Nama Pemohon...',
                    hintStyle: const TextStyle(fontSize: 12.5, color: AppTheme.textMuted),
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    filled: true,
                    fillColor: AppTheme.surfaceMuted,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppTheme.borderLight)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          ElevatedButton.icon(
            onPressed: _verifyTokenManually,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryBlue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 0,
            ),
            icon: const Icon(Icons.verified_rounded, size: 18),
            label: const Text('Otorisasi', style: TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  Widget _buildReleaseCard(Map<String, dynamic> loan, int index, bool isMobile) {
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
                    child: const Icon(Icons.key_rounded, color: AppTheme.primaryBlue, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${loan['room_code']} - ${loan['room_name']}', style: AppTheme.cardTitle(fontSize: 15.5)),
                      Text('Peminjam: ${loan['student_name']} (NIM: ${loan['nim']})', style: AppTheme.label(fontSize: 12, color: AppTheme.textSecondary)),
                    ],
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: const Color(0xFFEFF6FF), borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFFBFDBFE))),
                child: const Text('Maker Verified OK', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.primaryBlue)),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: AppTheme.borderLight),
          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: const Color(0xFFFEF3C7), borderRadius: BorderRadius.circular(10), border: Border.all(color: const Color(0xFFFDE68A))),
                  child: Row(
                    children: [
                      const Icon(Icons.meeting_room_rounded, size: 18, color: Color(0xFFB45309)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Ruang: ${loan['room_code']} — ${loan['room_name']}',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFFB45309)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(10)),
                  child: Text(
                    'Kode: ${loan['id']}',
                    style: AppTheme.mono(fontSize: 11, color: AppTheme.primaryBlue),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Diverifikasi Maker: ${loan['maker_verified_by']}', style: AppTheme.label(fontSize: 11.5, color: AppTheme.textMuted)),
              ElevatedButton.icon(
                onPressed: () => _releaseKey(index),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryBlue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  elevation: 0,
                ),
                icon: const Icon(Icons.check_circle_rounded, size: 16),
                label: const Text('Otorisasi Rilis Kunci Fisik', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActiveCard(Map<String, dynamic> active, int index, bool isMobile) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFDE68A), width: 1.3),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const Icon(Icons.vpn_key_rounded, color: Color(0xFFD97706), size: 22),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${active['room_code']} - ${active['room_name']}', style: AppTheme.cardTitle(fontSize: 14)),
                  Text('Peminjam: ${active['student_name']} (NIM: ${active['nim']}) • Dirilis: ${active['released_at']}', style: AppTheme.label(fontSize: 11.5, color: AppTheme.textSecondary)),
                ],
              ),
            ],
          ),
          ElevatedButton.icon(
            onPressed: () => _confirmReturnWithInspection(index),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.success,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              elevation: 0,
            ),
            icon: const Icon(Icons.inventory_2_rounded, size: 16),
            label: const Text('Konfirmasi Pengembalian', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11.5)),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyReleaseState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppTheme.borderLight)),
      child: Center(
        child: Column(
          children: [
            const Icon(Icons.vpn_key_off_rounded, size: 40, color: AppTheme.textMuted),
            const SizedBox(height: 10),
            Text('Tidak Ada Kunci yang Menunggu Otorisasi Checker', style: AppTheme.cardTitle(fontSize: 14.5)),
            const SizedBox(height: 4),
            Text('Semua kunci yang lolos verifikasi Petugas Loket (Maker) telah diserahkan.', style: AppTheme.body(fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyActiveState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppTheme.borderLight)),
      child: Center(
        child: Text('Semua kunci laboratorium telah berada rapi di lemari penyimpanan.', style: AppTheme.body(fontSize: 12.5)),
      ),
    );
  }
}
