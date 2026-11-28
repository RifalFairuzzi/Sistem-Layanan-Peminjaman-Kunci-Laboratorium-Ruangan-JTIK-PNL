import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../animated_widgets.dart';

class WelcomeRegistrationTimeline extends StatefulWidget {
  final bool isMobile;
  final VoidCallback onRegisterTap;
  final VoidCallback? onLoginTap;

  const WelcomeRegistrationTimeline({
    super.key,
    required this.isMobile,
    required this.onRegisterTap,
    this.onLoginTap,
  });

  @override
  State<WelcomeRegistrationTimeline> createState() =>
      _WelcomeRegistrationTimelineState();
}

class _WelcomeRegistrationTimelineState
    extends State<WelcomeRegistrationTimeline> {
  int _activePersona = 0; // 0: Mahasiswa, 1: Dosen, 2: Maker, 3: Checker

  final List<Map<String, dynamic>> _studentSteps = [
    {
      'step': '01',
      'title': 'Isi Formulir Mahasiswa',
      'desc':
          'Klik "Daftar Akun Baru", pilih peran Mahasiswa, lalu isi Nama, NIM (13 Digit), Program Studi (TRKJ/TRMM/TI/TRPL), dan kata sandi.',
      'icon': Icons.badge_rounded,
      'tag': 'Registrasi Mandiri',
      'color': AppTheme.primaryBlue,
    },
    {
      'step': '02',
      'title': 'Enkripsi & Status Pending',
      'desc':
          'Kata sandi dienkripsi aman. Akun dibuat dengan status awal terkunci (Pending Verification) demi keamanan aset lab.',
      'icon': Icons.lock_clock_rounded,
      'tag': 'Keamanan Kripto',
      'color': const Color(0xFF0284C7),
    },
    {
      'step': '03',
      'title': 'Validasi KTM di Loket Maker',
      'desc':
          'Tunjukkan KTM fisik ke Petugas 1 (Maker) di Loket Gedung JTIK. Petugas memverifikasi dan membuka kunci akun Anda.',
      'icon': Icons.how_to_reg_rounded,
      'tag': 'Verifikasi Maker',
      'color': AppTheme.warning,
    },
    {
      'step': '04',
      'title': 'Akun Aktif & Siap Pinjam',
      'desc':
          'Dashboard terbuka otomatis! Mahasiswa dapat langsung meminjam kunci ruangan sesuai Roster Digital atau mode Custom.',
      'icon': Icons.task_alt_rounded,
      'tag': 'Akses Penuh',
      'color': AppTheme.success,
    },
  ];

  final List<Map<String, dynamic>> _lecturerSteps = [
    {
      'step': '01',
      'title': 'Isi Formulir Dosen / Pengajar',
      'desc':
          'Klik "Daftar Akun Baru", pilih tab Dosen / Pengajar, isi Nama & Gelar Akademik, NIP (18 Digit) / NIDN, dan Homebase Lab.',
      'icon': Icons.school_rounded,
      'tag': 'Registrasi Dosen',
      'color': const Color(0xFF7C3AED),
    },
    {
      'step': '02',
      'title': 'Pencatatan Otoritas Staf',
      'desc':
          'Identitas pendidik dicatat pada antrean verifikasi staf pengajar dengan pengamanan jalur transmisi TLS 1.3.',
      'icon': Icons.admin_panel_settings_rounded,
      'tag': 'Pencatatan Pendidik',
      'color': const Color(0xFF9333EA),
    },
    {
      'step': '03',
      'title': 'Otorisasi oleh Maker / Kajur',
      'desc':
          'Petugas Maker atau Ketua Jurusan mengonfirmasi status kepegawaian staf pengajar aktif di Jurusan TIK PNL.',
      'icon': Icons.verified_user_rounded,
      'tag': 'Otorisasi Staf',
      'color': AppTheme.warning,
    },
    {
      'step': '04',
      'title': 'Hak Supervisi & Kunci Lab',
      'desc':
          'Dosen aktif dapat mengakses lab riset, mengawasi jadwal praktikum, dan meminjam kunci ruangan laboratorium.',
      'icon': Icons.vpn_key_rounded,
      'tag': 'Akses Riset & Lab',
      'color': AppTheme.success,
    },
  ];

  final List<Map<String, dynamic>> _makerSteps = [
    {
      'step': '01',
      'title': 'Penunjukan Resmi Kajur',
      'desc':
          'Akun Petugas 1 (Maker / Staf Loket) tidak didaftarkan publik, melainkan ditunjuk & diregistrasikan oleh Ketua Jurusan (Super Admin).',
      'icon': Icons.assignment_ind_rounded,
      'tag': 'Otoritas Khusus',
      'color': const Color(0xFFD97706),
    },
    {
      'step': '02',
      'title': 'Login Gatekeeper Tahap 1',
      'desc':
          'Petugas Maker masuk melalui tombol "Masuk ke Sistem" dengan memilih role Petugas Maker dan NIP/ID Pegawai resmi.',
      'icon': Icons.login_rounded,
      'tag': 'Autentikasi Petugas',
      'color': const Color(0xFFB45309),
    },
    {
      'step': '03',
      'title': 'Verifikasi Akun & Berkas',
      'desc':
          'Memeriksa kesesuaian KTM mahasiswa/dosen pendaftar baru serta menyaring permohonan peminjaman agar tidak bentrok roster.',
      'icon': Icons.fact_check_rounded,
      'tag': 'Tugas Loket (Maker)',
      'color': AppTheme.primaryBlue,
    },
    {
      'step': '04',
      'title': 'Teruskan ke Checker (PLP)',
      'desc':
          'Permohonan yang lolos verifikasi Maker otomatis masuk ke antrean Petugas 2 (Checker) untuk penyerahan kunci fisik.',
      'icon': Icons.forward_to_inbox_rounded,
      'tag': 'Four-Eyes Tahap 1',
      'color': AppTheme.success,
    },
  ];

  final List<Map<String, dynamic>> _checkerSteps = [
    {
      'step': '01',
      'title': 'Otorisasi Penunjukan PLP',
      'desc':
          'Akun Petugas 2 (Checker / PLP Laboratorium) ditetapkan dan diaktifkan langsung oleh Ketua Jurusan TIK (Super Admin).',
      'icon': Icons.engineering_rounded,
      'tag': 'Otoritas Khusus',
      'color': const Color(0xFF059669),
    },
    {
      'step': '02',
      'title': 'Login Gatekeeper Tahap 2',
      'desc':
          'Petugas Checker masuk menggunakan NIP/ID Petugas dan memilih role Petugas Checker pada form Login sistem.',
      'icon': Icons.security_rounded,
      'tag': 'Autentikasi PLP',
      'color': const Color(0xFF047857),
    },
    {
      'step': '03',
      'title': 'Otorisasi Rilis Kunci Fisik',
      'desc':
          'Mencocokkan kode pengajuan atau NIM peminjam yang sudah di-ACC Maker, lalu menyerahkan kunci fisik laboratorium.',
      'icon': Icons.vpn_key_rounded,
      'tag': 'Otorisasi Fisik',
      'color': AppTheme.primaryBlue,
    },
    {
      'step': '04',
      'title': 'Inspeksi Kembali & Ledger',
      'desc':
          'Mengonfirmasi pengembalian kunci fisik, mencatat laporan PDF resmi, dan mengunci transaksi pada rantai hash SHA-256.',
      'icon': Icons.inventory_2_rounded,
      'tag': 'Four-Eyes Tahap 2',
      'color': AppTheme.tealAccent,
    },
  ];

  @override
  Widget build(BuildContext context) {
    late Color activeColor;
    late Color activeBg;
    late Color activeBorder;
    late String sopLabel;
    late List<Map<String, dynamic>> currentSteps;
    late bool isPublicRegistration;

    switch (_activePersona) {
      case 1:
        activeColor = const Color(0xFF7C3AED);
        activeBg = const Color(0xFFF3E8FF);
        activeBorder = const Color(0xFFDDD6FE);
        sopLabel = 'SOP Pendaftaran Dosen';
        currentSteps = _lecturerSteps;
        isPublicRegistration = true;
        break;
      case 2:
        activeColor = const Color(0xFFD97706);
        activeBg = const Color(0xFFFEF3C7);
        activeBorder = const Color(0xFFFDE68A);
        sopLabel = 'SOP Petugas 1 (Maker)';
        currentSteps = _makerSteps;
        isPublicRegistration = false;
        break;
      case 3:
        activeColor = const Color(0xFF059669);
        activeBg = const Color(0xFFECFDF5);
        activeBorder = const Color(0xFFA7F3D0);
        sopLabel = 'SOP Petugas 2 (Checker)';
        currentSteps = _checkerSteps;
        isPublicRegistration = false;
        break;
      case 0:
      default:
        activeColor = AppTheme.primaryBlue;
        activeBg = const Color(0xFFEFF6FF);
        activeBorder = const Color(0xFFBFDBFE);
        sopLabel = 'SOP Pendaftaran Mahasiswa';
        currentSteps = _studentSteps;
        isPublicRegistration = true;
        break;
    }

    return FadeSlideIn(
      delay: const Duration(milliseconds: 350),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(widget.isMobile ? 22 : 36),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: AppTheme.borderLight, width: 1.2),
          boxShadow: AppTheme.cardShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Alur Prosedur Pendaftaran & Aktivasi Akun',
                        style: AppTheme.sectionTitle(fontSize: 18),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Panduan lengkap registrasi & otorisasi peran Mahasiswa, Dosen, Petugas Maker, dan Petugas Checker',
                        style: AppTheme.body(fontSize: 13),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: activeBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: activeBorder),
                  ),
                  child: Text(
                    sopLabel,
                    style: AppTheme.label(
                      color: activeColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // 4-Role Persona Toggle Pill
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppTheme.surfaceMuted,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.borderLight),
              ),
              child: Wrap(
                spacing: 4,
                runSpacing: 4,
                children: [
                  _buildPersonaTab(
                    index: 0,
                    label: 'Mahasiswa',
                    icon: Icons.school_rounded,
                    selectedColor: AppTheme.primaryBlue,
                  ),
                  _buildPersonaTab(
                    index: 1,
                    label: 'Dosen / Pengajar',
                    icon: Icons.co_present_rounded,
                    selectedColor: const Color(0xFF7C3AED),
                  ),
                  _buildPersonaTab(
                    index: 2,
                    label: 'Petugas Maker',
                    icon: Icons.support_agent_rounded,
                    selectedColor: const Color(0xFFD97706),
                  ),
                  _buildPersonaTab(
                    index: 3,
                    label: 'Petugas Checker',
                    icon: Icons.key_rounded,
                    selectedColor: const Color(0xFF059669),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Divider(height: 1, color: AppTheme.borderLight),
            const SizedBox(height: 24),

            // Steps Grid or Column
            widget.isMobile
                ? Column(
                    children: currentSteps
                        .map((s) => _buildTimelineCard(s))
                        .toList(),
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: currentSteps
                        .map(
                          (s) => Expanded(
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 6),
                              child: _buildTimelineCard(s),
                            ),
                          ),
                        )
                        .toList(),
                  ),

            const SizedBox(height: 20),

            // Bottom CTA Card
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                color: activeBg.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: activeBorder),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: activeBorder),
                    ),
                    child: Icon(Icons.info_outline_rounded,
                        color: activeColor, size: 20),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isPublicRegistration
                              ? (_activePersona == 0
                                  ? 'Belum memiliki akun Mahasiswa?'
                                  : 'Belum memiliki akun Dosen / Pengajar?')
                              : (_activePersona == 2
                                  ? 'Akses Khusus Petugas 1 (Maker)'
                                  : 'Akses Khusus Petugas 2 (Checker / PLP)'),
                          style: AppTheme.label(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          isPublicRegistration
                              ? 'Pendaftaran akun hanya membutuhkan waktu 1 menit. Verifikasi Maker dilakukan saat jam kerja JTIK.'
                              : 'Akun petugas Maker & Checker terdaftar oleh Ketua Jurusan (Kajur) untuk menjaga prinsip Four-Eyes Rule.',
                          style: AppTheme.body(fontSize: 11.5),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton.icon(
                    onPressed: isPublicRegistration
                        ? widget.onRegisterTap
                        : (widget.onLoginTap ?? widget.onRegisterTap),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: activeColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    icon: Icon(
                      isPublicRegistration
                          ? Icons.person_add_alt_1_rounded
                          : Icons.login_rounded,
                      size: 16,
                    ),
                    label: Text(
                      isPublicRegistration
                          ? 'Daftar Sekarang'
                          : 'Masuk Sebagai Petugas',
                      style: AppTheme.label(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPersonaTab({
    required int index,
    required String label,
    required IconData icon,
    required Color selectedColor,
  }) {
    final isSelected = _activePersona == index;
    return InkWell(
      onTap: () => setState(() => _activePersona = index),
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          boxShadow: isSelected ? AppTheme.softShadow : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected ? selectedColor : AppTheme.textSecondary,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: AppTheme.label(
                fontSize: 12.5,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? selectedColor : AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimelineCard(Map<String, dynamic> s) {
    final color = s['color'] as Color;
    final icon = s['icon'] as IconData;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceMuted,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: color.withValues(alpha: 0.25)),
                ),
                alignment: Alignment.center,
                child: Text(
                  s['step'] as String,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    color: color,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppTheme.borderLight),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 12, color: color),
                    const SizedBox(width: 4),
                    Text(
                      s['tag'] as String,
                      style: AppTheme.label(
                        fontSize: 10,
                        color: color,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            s['title'] as String,
            style: AppTheme.cardTitle(fontSize: 13.5),
          ),
          const SizedBox(height: 6),
          Text(
            s['desc'] as String,
            style: AppTheme.body(fontSize: 11.5, height: 1.5),
          ),
        ],
      ),
    );
  }
}
