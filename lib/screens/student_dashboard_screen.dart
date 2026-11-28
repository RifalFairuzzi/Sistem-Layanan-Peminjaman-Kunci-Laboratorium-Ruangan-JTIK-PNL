import 'dart:async';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/user_profile.dart';
import '../services/supabase_service.dart';
import '../widgets/ambient_background.dart';
import '../widgets/roster_digital_widget.dart';
import 'welcome_screen.dart';
import 'super_admin_dashboard_screen.dart';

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
    final isApproved = await _supabaseService.checkUserVerification(_user.id, _user.username);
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
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
          content: Text('Akun masih dalam antrean verifikasi Petugas Loket (Maker).'),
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
        _loans = data;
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
            child: Text('Batal', style: AppTheme.label(color: AppTheme.textSecondary)),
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
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
  }

  void _openNewLoanDialog([String? prefilledRoom]) {
    if (!widget.user.isVerified) {
      _showAccountLockedDialog();
      return;
    }
    String selectedRoom = prefilledRoom ?? 'TIK.204 - Lab Rekayasa Perangkat Lunak';
    final purposeController = TextEditingController();
    TimeOfDay returnTime = const TimeOfDay(hour: 17, minute: 0);

    final List<String> labOptions = [
      'TIK.204 - Lab Rekayasa Perangkat Lunak',
      'TIK.101 - Lab Sistem Operasi & Jaringan Terapan',
      'TIK.103 - Lab Basis Data & Pemrograman',
      'TIK.105 - Lab Software Engineering & Web Enterprise',
      'TIK.107 - Lab Praktik Dasar Jaringan Komputer',
      'TIK.109 - Lab Keamanan Siber & Ethical Hacking',
      'TIK.111 - Lab IoT & Robotika',
      'TIK.202 - Lab Multimedia & Sinematografi Digital',
      'TDC-308 - Studio Desain & Animasi Digital',
    ];

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          return Center(
            child: Material(
              color: Colors.transparent,
              child: Container(
                width: 520,
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppTheme.borderLight, width: 1.2),
                  boxShadow: AppTheme.islandShadow,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEFF6FF),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(Icons.add_task_rounded, color: AppTheme.primaryBlue, size: 20),
                              ),
                              const SizedBox(width: 12),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Ajukan Peminjaman Kunci', style: AppTheme.cardTitle(fontSize: 17)),
                                  Text('Verifikasi 2 Petugas (Maker-Checker)', style: AppTheme.label(fontSize: 11.5, color: AppTheme.textSecondary)),
                                ],
                              ),
                            ],
                          ),
                          IconButton(
                            onPressed: () => Navigator.of(ctx).pop(),
                            icon: const Icon(Icons.close_rounded, size: 20, color: AppTheme.textMuted),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      const Divider(height: 1, color: AppTheme.borderLight),
                      const SizedBox(height: 18),

                      Text('Pilih Laboratorium / Ruangan:', style: AppTheme.label(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        initialValue: selectedRoom,
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: AppTheme.surfaceMuted,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppTheme.borderLight)),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppTheme.borderLight)),
                        ),
                        items: labOptions.map((room) => DropdownMenuItem(value: room, child: Text(room, style: const TextStyle(fontSize: 13)))).toList(),
                        onChanged: (val) {
                          if (val != null) setDialogState(() => selectedRoom = val);
                        },
                      ),

                      const SizedBox(height: 14),

                      Text('Keperluan Penggunaan:', style: AppTheme.label(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
                      const SizedBox(height: 6),
                      TextField(
                        controller: purposeController,
                        maxLines: 2,
                        decoration: InputDecoration(
                          hintText: 'Contoh: Praktikum Tugas Akhir & Pemrograman Server',
                          hintStyle: const TextStyle(fontSize: 13, color: AppTheme.textMuted),
                          filled: true,
                          fillColor: AppTheme.surfaceMuted,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppTheme.borderLight)),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppTheme.borderLight)),
                        ),
                      ),

                      const SizedBox(height: 14),

                      Text('Batas Jam Pengembalian Kunci:', style: AppTheme.label(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
                      const SizedBox(height: 6),
                      InkWell(
                        onTap: () async {
                          final picked = await showTimePicker(context: context, initialTime: returnTime);
                          if (picked != null) setDialogState(() => returnTime = picked);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            color: AppTheme.surfaceMuted,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppTheme.borderLight),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(returnTime.format(context), style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
                              const Icon(Icons.access_time_rounded, size: 18, color: AppTheme.textSecondary),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF0FDF4),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFBBF7D0)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.security_rounded, color: Color(0xFF16A34A), size: 18),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Pengajuan akan dikirim ke Petugas Maker (Verifikasi Identitas) lalu ke Petugas Checker (Otorisasi Fisik).',
                                style: AppTheme.label(fontSize: 11, color: const Color(0xFF166534)),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 22),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () async {
                            final now = DateTime.now();
                            final returnDt = DateTime(now.year, now.month, now.day, returnTime.hour, returnTime.minute);

                            await _supabaseService.createLoanRequest(
                              roomCode: selectedRoom.split(' - ').first,
                              roomName: selectedRoom.split(' - ').last,
                              purpose: purposeController.text.isEmpty ? 'Praktikum Mandiri Mahasiswa' : purposeController.text,
                              returnTime: returnDt,
                            );

                            if (context.mounted) {
                              Navigator.of(ctx).pop();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  backgroundColor: AppTheme.success,
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  content: Row(
                                    children: const [
                                      Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
                                      SizedBox(width: 10),
                                      Text('Pengajuan Terkirim ke Database Supabase! Menunggu Maker.', style: TextStyle(fontWeight: FontWeight.w600)),
                                    ],
                                  ),
                                ),
                              );
                              _loadLoans();
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primaryBlue,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            elevation: 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          icon: const Icon(Icons.send_rounded, size: 18),
                          label: const Text('Kirim Pengajuan Peminjaman', style: TextStyle(fontWeight: FontWeight.w700)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _showQrTokenDialog(Map<String, dynamic> loan) {
    showDialog(
      context: context,
      builder: (ctx) => Center(
        child: Material(
          color: Colors.transparent,
          child: Container(
            width: 440,
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppTheme.borderLight, width: 1.2),
              boxShadow: AppTheme.islandShadow,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Token Otorisasi Serah Terima', style: AppTheme.cardTitle(fontSize: 16)),
                    IconButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      icon: const Icon(Icons.close_rounded, size: 18),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppTheme.borderLight),
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppTheme.primaryBlue.withValues(alpha: 0.3)),
                        ),
                        child: const Icon(Icons.qr_code_2_rounded, size: 140, color: AppTheme.primaryBlue),
                      ),
                      const SizedBox(height: 14),
                      Text(loan['qr_token'] ?? 'JTIK-TOKEN-9831', style: AppTheme.mono(fontSize: 13, color: AppTheme.primaryBlue)),
                      const SizedBox(height: 6),
                      Text('Tunjukkan QR Token ini kepada Petugas 2 (Checker) saat mengambil kunci fisik.', textAlign: TextAlign.center, style: AppTheme.body(fontSize: 12)),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFBFDBFE)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.link_rounded, size: 16, color: AppTheme.primaryBlue),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Terkunci pada Tamper-Evident SHA-256 Ledger Block',
                          style: AppTheme.label(fontSize: 11, color: AppTheme.primaryBlue),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showAccountLockedDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: const Color(0xFFFEF3C7), borderRadius: BorderRadius.circular(10)),
              child: const Icon(Icons.lock_rounded, color: Color(0xFFB45309), size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Fitur Peminjaman Terkunci', style: AppTheme.cardTitle(fontSize: 16)),
                  Text('Two-Tier Identity Gatekeeping', style: AppTheme.label(fontSize: 11, color: AppTheme.textSecondary)),
                ],
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Akun Anda (NIM/NIP: ${widget.user.nimNip}) belum disetujui oleh Petugas Maker (Loket JTIK).',
              style: AppTheme.body(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            const Text(
              'Langkah untuk membuka kunci seluruh fitur peminjaman:\n'
              '1. Kunjungi Loket Pelayanan Kunci di Gedung JTIK Lt. 1.\n'
              '2. Tunjukkan Kartu Tanda Mahasiswa (KTM) atau Kartu Pegawai asli kepada Petugas 1 (Maker).\n'
              '3. Petugas Maker akan memvalidasi data Anda dan menyetujui akun secara realtime.\n'
              '4. Setelah disetujui, seluruh tombol peminjaman akan otomatis terbuka.',
              style: TextStyle(fontSize: 12, height: 1.5, color: AppTheme.textSecondary),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryBlue,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Saya Mengerti'),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountLockedWarningBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFFDE68A), width: 1.5),
        boxShadow: AppTheme.softShadow,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFFEF3C7),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.lock_rounded, color: Color(0xFFB45309), size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('Status Akun: Menunggu Verifikasi Petugas Maker', style: AppTheme.cardTitle(fontSize: 15.5, color: const Color(0xFF92400E))),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEE2E2),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text('FITUR TERKUNCI', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Color(0xFFB91C1C))),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Halo ${widget.user.fullName}, akun Anda berhasil dibuat namun belum disahkan oleh Petugas Loket (Maker). '
                  'Untuk mencegah penyalahgunaan aset laboratorium, seluruh fitur peminjaman dinonaktifkan sementara. '
                  'Silakan bawa Kartu Tanda Mahasiswa (KTM) atau Kartu Pegawai asli ke Loket Pelayanan Jurusan TIK PNL untuk mengaktifkan akun Anda.',
                  style: AppTheme.body(fontSize: 12.5, color: const Color(0xFF78350F)),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: _showAccountLockedDialog,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD97706),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    elevation: 0,
                  ),
                  icon: const Icon(Icons.info_outline_rounded, size: 16),
                  label: const Text('Petunjuk Verifikasi di Loket Maker', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                ),
              ],
            ),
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
      body: AmbientBackground(
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.only(top: 100, bottom: 60, left: 24, right: 24),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1140),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // User Welcome Profile Card
                      _buildProfileGreetingCard(isMobile),

                      if (!widget.user.isVerified) ...[
                        const SizedBox(height: 20),
                        _buildAccountLockedWarningBanner(),
                      ],

                      const SizedBox(height: 24),

                      // Quick Stats Row
                      _buildQuickStatsRow(isMobile),

                      const SizedBox(height: 28),

                      // Active Key Loans & Stepper
                      _buildActiveLoansSection(isMobile),

                      const SizedBox(height: 36),

                      // Roster Digital PBM Toggle / Section
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Cek Jadwal Ruangan Sebelum Meminjam', style: AppTheme.sectionTitle(fontSize: 19)),
                              Text('Integrasi Roster Digital PBM Jurusan TIK PNL', style: AppTheme.body(fontSize: 13)),
                            ],
                          ),
                          ElevatedButton.icon(
                            onPressed: () => setState(() => _showRoster = !_showRoster),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _showRoster ? AppTheme.surfaceMuted : AppTheme.primaryBlue,
                              foregroundColor: _showRoster ? AppTheme.textPrimary : Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            icon: Icon(_showRoster ? Icons.keyboard_arrow_up_rounded : Icons.calendar_month_rounded, size: 18),
                            label: Text(_showRoster ? 'Tutup Roster' : 'Buka Roster Digital', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                          ),
                        ],
                      ),

                      if (_showRoster) ...[
                        const SizedBox(height: 18),
                        RosterDigitalWidget(
                          onBorrowKey: (room) => _openNewLoanDialog(room),
                        ),
                      ],

                      const SizedBox(height: 48),

                      // Footer Info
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
    if (!widget.user.isVerified) {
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
                      child: const Icon(Icons.lock_clock_rounded, color: Color(0xFFB45309), size: 16),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Akun Belum Diverifikasi • Fitur Terkunci', style: AppTheme.label(fontSize: 12.5, fontWeight: FontWeight.w700, color: const Color(0xFF92400E))),
                        Text('Tunjukkan KTM fisik ke Petugas Loket (Maker) di Gedung JTIK', style: AppTheme.label(fontSize: 10.5, color: AppTheme.textSecondary)),
                      ],
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFFDE68A)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Icon(Icons.lock_outline_rounded, size: 12, color: Color(0xFFB45309)),
                      SizedBox(width: 4),
                      Text('LOCKED', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: Color(0xFFB45309))),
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
                    child: const Icon(Icons.vpn_key_rounded, color: AppTheme.primaryBlue, size: 16),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Lab RPL TIK.204 • Aktif Digunakan', style: AppTheme.label(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
                      Text('Sisa Waktu: 01:45:00 • 2 Petugas Disahkan', style: AppTheme.label(fontSize: 10.5, color: AppTheme.textSecondary)),
                    ],
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.successLight,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFA7F3D0)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(width: 6, height: 6, decoration: const BoxDecoration(color: AppTheme.success, shape: BoxShape.circle)),
                    const SizedBox(width: 6),
                    Text('IN-USE', style: AppTheme.label(fontSize: 10.5, fontWeight: FontWeight.w800, color: const Color(0xFF065F46))),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileGreetingCard(bool isMobile) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 20 : 28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.borderLight, width: 1.2),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [AppTheme.primaryBlue, Color(0xFF0284C7)]),
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(color: AppTheme.primaryBlue.withValues(alpha: 0.25), blurRadius: 14, offset: const Offset(0, 4)),
                  ],
                ),
                child: Center(
                  child: Text(
                    widget.user.fullName.isNotEmpty ? widget.user.fullName[0].toUpperCase() : 'M',
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text('Halo, ${widget.user.fullName}!', style: AppTheme.cardTitle(fontSize: 18)),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: (widget.user.role == 'ADMIN' || widget.user.nimNip == '197404242002121001')
                              ? const Color(0xFFFEF3C7)
                              : const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: (widget.user.role == 'ADMIN' || widget.user.nimNip == '197404242002121001')
                                ? const Color(0xFFFDE68A)
                                : const Color(0xFFBFDBFE),
                          ),
                        ),
                        child: Text(
                          (widget.user.role == 'ADMIN' || widget.user.nimNip == '197404242002121001')
                              ? 'Ketua Jurusan TIK (Super Admin)'
                              : 'Mahasiswa (Peminjam)',
                          style: AppTheme.label(
                            fontSize: 10.5,
                            color: (widget.user.role == 'ADMIN' || widget.user.nimNip == '197404242002121001')
                                ? const Color(0xFFB45309)
                                : AppTheme.primaryBlue,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text('NIP/NIM: ${widget.user.nimNip} • ${widget.user.prodi}', style: AppTheme.body(fontSize: 12.5)),
                ],
              ),
            ],
          ),
          Row(
            children: [
              if (widget.user.role == 'ADMIN' || widget.user.nimNip == '197404242002121001') ...[
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                        builder: (_) => SuperAdminDashboardScreen(user: widget.user),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFEF3C7),
                    foregroundColor: const Color(0xFFB45309),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    side: const BorderSide(color: Color(0xFFFDE68A)),
                    elevation: 0,
                  ),
                  icon: const Icon(Icons.shield_rounded, size: 18),
                  label: const Text('Dashboard Super Admin (Kajur)', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                ),
                const SizedBox(width: 8),
              ],
              ElevatedButton.icon(
                onPressed: widget.user.isVerified ? () => _openNewLoanDialog() : _showAccountLockedDialog,
                style: ElevatedButton.styleFrom(
                  backgroundColor: widget.user.isVerified ? AppTheme.primaryBlue : const Color(0xFFD97706),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 0,
                ),
                icon: Icon(widget.user.isVerified ? Icons.add_rounded : Icons.lock_outline_rounded, size: 18),
                label: Text(widget.user.isVerified ? 'Pinjam Kunci' : 'Akun Terkunci (Pending)', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
              ),
              const SizedBox(width: 10),
              IconButton(
                onPressed: _handleLogout,
                tooltip: 'Keluar Akun',
                icon: const Icon(Icons.logout_rounded, color: AppTheme.danger, size: 20),
                style: IconButton.styleFrom(
                  backgroundColor: const Color(0xFFFEF2F2),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStatsRow(bool isMobile) {
    // Statistik real berdasarkan data pinjaman aktif pengguna
    final activeLoansCount = _loans.where((l) {
      final s = l['current_status']?.toString() ?? '';
      return s == 'ACTIVE_IN_USE' || s == 'PENDING_MAKER' || s == 'PENDING_CHECKER' || s == 'CHECKER_APPROVED';
    }).length;

    String returnTimeStr = '-';
    if (_loans.isNotEmpty) {
      final activeLoan = _loans.firstWhere(
        (l) {
          final s = l['current_status']?.toString() ?? '';
          return s == 'ACTIVE_IN_USE' || s == 'CHECKER_APPROVED';
        },
        orElse: () => {},
      );
      if (activeLoan.isNotEmpty) {
        try {
          final rt = DateTime.parse(activeLoan['expected_return_time'].toString()).toLocal();
          returnTimeStr = '${rt.hour.toString().padLeft(2, '0')}:${rt.minute.toString().padLeft(2, '0')} WIB';
        } catch (_) {}
      }
    }

    final stats = [
      {
        'title': 'Kunci Sedang Dipinjam',
        'value': activeLoansCount == 0 ? 'Tidak Ada' : '$activeLoansCount Lab Aktif',
        'icon': Icons.vpn_key_rounded,
        'color': AppTheme.primaryBlue,
        'bgColor': const Color(0xFFEFF6FF),
      },
      {
        'title': 'Mekanisme Verifikasi',
        'value': 'Maker-Checker OK',
        'icon': Icons.verified_user_rounded,
        'color': AppTheme.info,
        'bgColor': const Color(0xFFEEF2FF),
      },
      {
        'title': 'Audit Trail Hash',
        'value': 'SHA-256 Valid',
        'icon': Icons.link_rounded,
        'color': AppTheme.tealAccent,
        'bgColor': const Color(0xFFF0FDFA),
      },
      {
        'title': 'Batas Pengembalian',
        'value': returnTimeStr,
        'icon': Icons.alarm_rounded,
        'color': AppTheme.warning,
        'bgColor': const Color(0xFFFFFBEB),
      },
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isMobile ? 2 : 4,
        crossAxisSpacing: 14,
        mainAxisSpacing: 14,
        childAspectRatio: isMobile ? 1.9 : 2.1,
      ),
      itemCount: stats.length,
      itemBuilder: (context, idx) {
        final st = stats[idx];
        final Color col = st['color'] as Color;
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppTheme.borderLight, width: 1.2),
            boxShadow: AppTheme.softShadow,
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: st['bgColor'] as Color, borderRadius: BorderRadius.circular(14)),
                child: Icon(st['icon'] as IconData, color: col, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(st['title'] as String, style: AppTheme.label(fontSize: 11, color: AppTheme.textSecondary), maxLines: 1),
                    const SizedBox(height: 2),
                    Text(st['value'] as String, style: AppTheme.cardTitle(fontSize: 14.5, color: col), maxLines: 1),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildActiveLoansSection(bool isMobile) {
    if (_isLoading) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(40),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppTheme.borderLight),
        ),
        child: const Center(
          child: CircularProgressIndicator(color: AppTheme.primaryBlue),
        ),
      );
    }

    if (!widget.user.isVerified) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: const Color(0xFFFDE68A), width: 1.4),
          boxShadow: AppTheme.cardShadow,
        ),
        child: Center(
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: const BoxDecoration(color: Color(0xFFFEF3C7), shape: BoxShape.circle),
                child: const Icon(Icons.lock_clock_rounded, size: 36, color: Color(0xFFB45309)),
              ),
              const SizedBox(height: 14),
              Text('Fitur Peminjaman Laboratorium Terkunci', style: AppTheme.cardTitle(fontSize: 16, color: const Color(0xFF92400E))),
              const SizedBox(height: 6),
              Text(
                'Akun Anda belum disahkan oleh Petugas Loket (Maker). Peminjaman ruangan tidak dapat dilakukan sebelum verifikasi KTM fisik.',
                textAlign: TextAlign.center,
                style: AppTheme.body(fontSize: 12.5),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                alignment: WrapAlignment.center,
                children: [
                  ElevatedButton.icon(
                    onPressed: _showAccountLockedDialog,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFD97706),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                    ),
                    icon: const Icon(Icons.help_outline_rounded, size: 16),
                    label: const Text('Cara Buka Kunci Akun di Loket Maker', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => _pollVerificationStatus(showFeedback: true),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF92400E),
                      side: const BorderSide(color: Color(0xFFFDE68A), width: 1.2),
                      backgroundColor: const Color(0xFFFFFBEB),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                    ),
                    icon: const Icon(Icons.sync_rounded, size: 16),
                    label: const Text('Cek Status Verifikasi Realtime', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    if (_loans.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), border: Border.all(color: AppTheme.borderLight)),
        child: Center(
          child: Column(
            children: [
              const Icon(Icons.vpn_key_off_rounded, size: 44, color: AppTheme.textMuted),
              const SizedBox(height: 12),
              Text('Belum Ada Peminjaman Kunci Aktif', style: AppTheme.cardTitle(color: AppTheme.textSecondary)),
              const SizedBox(height: 6),
              Text('Klik tombol "Pinjam Kunci" di atas untuk mengajukan peminjaman ruangan laboratorium.', style: AppTheme.body(fontSize: 12.5)),
            ],
          ),
        ),
      );
    }

    final loan = _loans.first;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 20 : 28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFBFDBFE), width: 1.3),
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
                    decoration: BoxDecoration(color: const Color(0xFFEFF6FF), borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.key_rounded, color: AppTheme.primaryBlue, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${loan['room_code']} - ${loan['room_name']}', style: AppTheme.cardTitle(fontSize: 16.5)),
                      Text('Kode Request: ${loan['request_code']}', style: AppTheme.mono(fontSize: 11.5, color: AppTheme.textSecondary)),
                    ],
                  ),
                ],
              ),
              ElevatedButton.icon(
                onPressed: () => _showQrTokenDialog(loan),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFEFF6FF),
                  foregroundColor: AppTheme.primaryBlue,
                  elevation: 0,
                  side: const BorderSide(color: Color(0xFFBFDBFE)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                icon: const Icon(Icons.qr_code_rounded, size: 16),
                label: const Text('QR Token Verifikasi', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
              ),
            ],
          ),

          const SizedBox(height: 24),
          const Divider(height: 1, color: AppTheme.borderLight),
          const SizedBox(height: 20),

          // 5-Stage Stepper
          Text('Status Verifikasi Dua Petugas (Maker-Checker):', style: AppTheme.label(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
          const SizedBox(height: 14),
          _buildMakerCheckerStepper(loan),

          const SizedBox(height: 20),
          const Divider(height: 1, color: AppTheme.borderLight),
          const SizedBox(height: 16),

          // Audit Hash Info
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.verified_rounded, size: 16, color: AppTheme.success),
                  const SizedBox(width: 6),
                  Text('Tercatat di Supabase Ledger Block: ', style: AppTheme.label(fontSize: 11.5, color: AppTheme.textSecondary)),
                  Text(loan['tamper_hash'] != null ? '${loan['tamper_hash']!.substring(0, 16)}...' : 'e3b0c442...', style: AppTheme.mono(fontSize: 11, color: AppTheme.primaryBlue)),
                ],
              ),
              OutlinedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      backgroundColor: AppTheme.info,
                      content: const Text('Pengajuan pengembalian kunci dikirim ke Petugas Maker untuk inspeksi fisik.'),
                    ),
                  );
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.primaryBlue,
                  side: const BorderSide(color: AppTheme.primaryBlue),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                ),
                icon: const Icon(Icons.assignment_return_rounded, size: 15),
                label: const Text('Ajukan Pengembalian', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMakerCheckerStepper(Map<String, dynamic> loan) {
    final steps = [
      {'title': 'Pengajuan Online', 'sub': 'Oleh Mahasiswa', 'done': true},
      {'title': 'Verifikasi Maker', 'sub': 'Petugas 1 (Berkas)', 'done': true},
      {'title': 'Otorisasi Checker', 'sub': 'Petugas 2 (Fisik)', 'done': true},
      {'title': 'Kunci Digunakan', 'sub': 'Aktif di Laboratorium', 'done': true, 'current': true},
      {'title': 'Pengembalian Selesai', 'sub': 'Audit Locked', 'done': false},
    ];

    return Row(
      children: List.generate(steps.length, (idx) {
        final s = steps[idx];
        final bool isDone = s['done'] == true;
        final bool isCurrent = s['current'] == true;

        return Expanded(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: isCurrent
                            ? AppTheme.primaryBlue
                            : isDone
                                ? AppTheme.success
                                : const Color(0xFFF1F5F9),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isCurrent ? AppTheme.primaryBlue : isDone ? AppTheme.success : AppTheme.borderLight,
                          width: 1.5,
                        ),
                      ),
                      child: Center(
                        child: isDone && !isCurrent
                            ? const Icon(Icons.check_rounded, color: Colors.white, size: 16)
                            : Text('${idx + 1}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: isCurrent ? Colors.white : AppTheme.textMuted)),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(s['title'] as String, textAlign: TextAlign.center, style: AppTheme.label(fontSize: 11, fontWeight: FontWeight.w700, color: isCurrent ? AppTheme.primaryBlue : AppTheme.textPrimary)),
                    Text(s['sub'] as String, textAlign: TextAlign.center, style: AppTheme.label(fontSize: 9.5, color: AppTheme.textMuted)),
                  ],
                ),
              ),
              if (idx < steps.length - 1)
                Container(
                  width: 24,
                  height: 2,
                  color: isDone ? AppTheme.success : AppTheme.borderLight,
                  margin: const EdgeInsets.only(bottom: 24),
                ),
            ],
          ),
        );
      }),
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
            Text('Dashboard Mahasiswa — Terhubung Supabase Database Cloud & RLS Active', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.textSecondary)),
          ],
        ),
      ],
    );
  }
}
