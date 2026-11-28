import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../animated_widgets.dart';

class WelcomeRegistrationTimeline extends StatefulWidget {
  final bool isMobile;
  final VoidCallback onRegisterTap;

  const WelcomeRegistrationTimeline({
    super.key,
    required this.isMobile,
    required this.onRegisterTap,
  });

  @override
  State<WelcomeRegistrationTimeline> createState() =>
      _WelcomeRegistrationTimelineState();
}

class _WelcomeRegistrationTimelineState
    extends State<WelcomeRegistrationTimeline> {
  int _activePersona = 0; // 0: Mahasiswa, 1: Dosen

  final List<Map<String, dynamic>> _studentSteps = [
    {
      'step': '01',
      'title': 'Formulir Registrasi Mahasiswa',
      'desc':
          'Input Nama Lengkap, NIM resmi (13 Digit), dan pilih Program Studi (TRKJ, TRMM, TI, atau TRPL) serta kata sandi.',
      'icon': Icons.badge_rounded,
      'tag': 'Data Mahasiswa',
      'color': AppTheme.primaryBlue,
    },
    {
      'step': '02',
      'title': 'Enkripsi & Status Pending',
      'desc':
          'Kata sandi diamankan secara kriptografis. Akun terdaftar di sistem dengan status awal menunggu validasi berkas.',
      'icon': Icons.lock_clock_rounded,
      'tag': 'Keamanan Kripto',
      'color': const Color(0xFF0284C7),
    },
    {
      'step': '03',
      'title': 'Verifikasi Petugas Maker',
      'desc':
          'Petugas 1 (Maker) memvalidasi keabsahan data NIM & kartu identitas mahasiswa untuk mencegah akun fiktif/anonim.',
      'icon': Icons.how_to_reg_rounded,
      'tag': 'Verifikasi Identitas',
      'color': AppTheme.warning,
    },
    {
      'step': '04',
      'title': 'Akun Aktif & Peminjaman Siap',
      'desc':
          'Akun aktif 100%! Mahasiswa dapat langsung mengajukan kunci lab sesuai roster digital kelas atau mode custom.',
      'icon': Icons.task_alt_rounded,
      'tag': 'Akses Penuh',
      'color': AppTheme.success,
    },
  ];

  final List<Map<String, dynamic>> _lecturerSteps = [
    {
      'step': '01',
      'title': 'Formulir Registrasi Dosen',
      'desc':
          'Input Nama Lengkap & Gelar Akademik, NIP (18 Digit) atau NIDN, serta pilih Homebase Jurusan / Laboratorium riset.',
      'icon': Icons.school_rounded,
      'tag': 'Data Dosen',
      'color': const Color(0xFF7C3AED),
    },
    {
      'step': '02',
      'title': 'Pencatatan Otoritas Staf',
      'desc':
          'Data pendidik dicatat dalam antrean supervisi akademik dengan proteksi transmisi TLS 1.3 dan enkripsi at-rest.',
      'icon': Icons.admin_panel_settings_rounded,
      'tag': 'Pencatatan Pendidik',
      'color': const Color(0xFF9333EA),
    },
    {
      'step': '03',
      'title': 'Validasi NIP oleh Petugas Maker',
      'desc':
          'Petugas Maker mengonfirmasi status kepegawaian staf pengajar aktif di lingkungan Jurusan TIK PNL.',
      'icon': Icons.verified_user_rounded,
      'tag': 'Otorisasi Staf',
      'color': AppTheme.warning,
    },
    {
      'step': '04',
      'title': 'Hak Supervisi & Kunci Lab Aktif',
      'desc':
          'Dosen dapat mengawasi praktikum, mengakses ruangan laboratorium riset, dan menyetujui aktivitas riset mahasiswa.',
      'icon': Icons.vpn_key_rounded,
      'tag': 'Akses Riset & Lab',
      'color': AppTheme.success,
    },
  ];

  @override
  Widget build(BuildContext context) {
    final isMahasiswa = _activePersona == 0;
    final activeColor =
        isMahasiswa ? AppTheme.primaryBlue : const Color(0xFF7C3AED);
    final activeBg =
        isMahasiswa ? const Color(0xFFEFF6FF) : const Color(0xFFF3E8FF);
    final activeBorder =
        isMahasiswa ? const Color(0xFFBFDBFE) : const Color(0xFFDDD6FE);
    final currentSteps = isMahasiswa ? _studentSteps : _lecturerSteps;

    return FadeSlideIn(
      delay: const Duration(milliseconds: 450),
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
                        'Alur Prosedur Pendaftaran Akun',
                        style: AppTheme.sectionTitle(fontSize: 18),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Tahapan registrasi resmi untuk Mahasiswa dan Dosen / Pengajar Jurusan TIK PNL',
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
                    isMahasiswa ? 'SOP Mahasiswa' : 'SOP Dosen / Pengajar',
                    style: AppTheme.label(
                      color: activeColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Persona Toggle Pill
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppTheme.surfaceMuted,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.borderLight),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildPersonaTab(
                    index: 0,
                    label: 'Mahasiswa',
                    icon: Icons.school_rounded,
                    selectedColor: AppTheme.primaryBlue,
                    isSelected: isMahasiswa,
                  ),
                  const SizedBox(width: 4),
                  _buildPersonaTab(
                    index: 1,
                    label: 'Dosen / Pengajar',
                    icon: Icons.co_present_rounded,
                    selectedColor: const Color(0xFF7C3AED),
                    isSelected: !isMahasiswa,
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
                        .map((s) => _buildTimelineCard(s, activeColor))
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
                              child: _buildTimelineCard(s, activeColor),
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
                          isMahasiswa
                              ? 'Belum memiliki akun Mahasiswa?'
                              : 'Belum memiliki akun Dosen / Pengajar?',
                          style: AppTheme.label(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Pendaftaran akun hanya membutuhkan waktu 1 menit. Verifikasi Maker dilakukan saat jam kerja JTIK.',
                          style: AppTheme.body(fontSize: 11.5),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton.icon(
                    onPressed: widget.onRegisterTap,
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
                    icon: const Icon(Icons.person_add_alt_1_rounded, size: 16),
                    label: Text(
                      'Daftar Sekarang',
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
    required bool isSelected,
  }) {
    return InkWell(
      onTap: () => setState(() => _activePersona = index),
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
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

  Widget _buildTimelineCard(Map<String, dynamic> s, Color themeColor) {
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
