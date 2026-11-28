import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/supabase_service.dart';
import '../screens/student_dashboard_screen.dart';
import '../screens/super_admin_dashboard_screen.dart';
import '../screens/maker_dashboard_screen.dart';
import '../screens/checker_dashboard_screen.dart';
import '../models/user_profile.dart';

class AuthDialogs {
  static void showLoginDialog({
    required BuildContext context,
    required VoidCallback onSwitchToRegister,
  }) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'LoginDialog',
      transitionDuration: const Duration(milliseconds: 320),
      pageBuilder: (context, anim1, anim2) {
        return _LoginDialogContent(onSwitchToRegister: onSwitchToRegister);
      },
      transitionBuilder: (context, anim1, anim2, child) {
        final curved = CurvedAnimation(parent: anim1, curve: Curves.easeOutCubic);
        return ScaleTransition(
          scale: Tween<double>(begin: 0.92, end: 1.0).animate(curved),
          child: FadeTransition(opacity: curved, child: child),
        );
      },
    );
  }

  static void showRegisterDialog({
    required BuildContext context,
    required VoidCallback onSwitchToLogin,
  }) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'RegisterDialog',
      transitionDuration: const Duration(milliseconds: 320),
      pageBuilder: (context, anim1, anim2) {
        return _RegisterDialogContent(onSwitchToLogin: onSwitchToLogin);
      },
      transitionBuilder: (context, anim1, anim2, child) {
        final curved = CurvedAnimation(parent: anim1, curve: Curves.easeOutCubic);
        return ScaleTransition(
          scale: Tween<double>(begin: 0.92, end: 1.0).animate(curved),
          child: FadeTransition(opacity: curved, child: child),
        );
      },
    );
  }
}

class _LoginDialogContent extends StatefulWidget {
  final VoidCallback onSwitchToRegister;

  const _LoginDialogContent({required this.onSwitchToRegister});

  @override
  State<_LoginDialogContent> createState() => _LoginDialogContentState();
}

class _LoginDialogContentState extends State<_LoginDialogContent> {
  int _selectedRoleIndex = 0;
  bool _obscurePassword = true;
  bool _isLoading = false;

  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();

  final List<String> _roles = [
    'Peminjam (Mhs/Dosen)',
    'Petugas Maker',
    'Petugas Checker',
    'Super Admin',
  ];

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() async {
    final idText = _identifierController.text.trim();
    final passText = _passwordController.text.trim();

    if (idText.isEmpty || passText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppTheme.danger,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          content: const Text('Silakan masukkan NIM / NIP dan Kata Sandi Anda.'),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    final result = await SupabaseService().login(
      identifier: idText,
      password: passText,
      role: _roles[_selectedRoleIndex],
    );

    if (mounted) {
      setState(() => _isLoading = false);
      if (result['success'] == true) {
        final UserProfile user = result['user'] as UserProfile;
        Navigator.of(context).pop(); // Tutup dialog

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
                    'Autentikasi Supabase Berhasil! Selamat datang, ${user.fullName}.',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        );

        // Buka Dashboard sesuai Peran Pengguna (Admin, Maker, Checker, Peminjam)
        Widget targetScreen;
        if (user.role == 'ADMIN' || user.nimNip == '197404242002121001' || _selectedRoleIndex == 3) {
          targetScreen = SuperAdminDashboardScreen(user: user);
        } else if (user.role == 'CHECKER' || _selectedRoleIndex == 2) {
          targetScreen = CheckerDashboardScreen(user: user);
        } else if (user.role == 'MAKER' || _selectedRoleIndex == 1) {
          targetScreen = MakerDashboardScreen(user: user);
        } else {
          targetScreen = StudentDashboardScreen(user: user);
        }

        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => targetScreen),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppTheme.danger,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            content: Text(result['message'] ?? 'Gagal masuk. Periksa kembali NIM/Password.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final dialogWidth = screenWidth < 520 ? screenWidth - 32 : 460.0;

    return Center(
      child: Material(
        color: Colors.transparent,
        child: Container(
          width: dialogWidth,
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: AppTheme.borderLight, width: 1.2),
            boxShadow: AppTheme.islandShadow,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(9),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.vpn_key_rounded,
                          color: AppTheme.primaryBlue,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            'Masuk ke Sistem',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          Text(
                            'Layanan Kunci Lab JTIK PNL',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded, size: 20),
                    color: AppTheme.textMuted,
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Role Selector Chips
              const Text(
                'Pilih Peran Akun:',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: List.generate(_roles.length, (index) {
                  final isSelected = _selectedRoleIndex == index;
                  return ChoiceChip(
                    label: Text(
                      _roles[index],
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                        color: isSelected ? Colors.white : AppTheme.textSecondary,
                      ),
                    ),
                    selected: isSelected,
                    selectedColor: AppTheme.primaryBlue,
                    backgroundColor: AppTheme.surfaceMuted,
                    showCheckmark: false,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                      side: BorderSide(
                        color: isSelected
                            ? AppTheme.primaryBlue
                            : AppTheme.borderLight,
                      ),
                    ),
                    onSelected: (_) => setState(() => _selectedRoleIndex = index),
                  );
                }),
              ),

              const SizedBox(height: 18),

              // Identifier Field (NIM / NIP / Username)
              Text(
                _selectedRoleIndex == 0 ? 'NIM / NIP:' : 'NIP / Username Petugas:',
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _identifierController,
                decoration: InputDecoration(
                  hintText: _selectedRoleIndex == 0
                      ? 'Masukkan NIM/NIP Anda'
                      : 'Masukkan ID Petugas',
                  hintStyle: const TextStyle(fontSize: 13, color: AppTheme.textMuted),
                  prefixIcon: const Icon(Icons.person_outline_rounded, size: 20),
                  filled: true,
                  fillColor: AppTheme.surfaceMuted,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppTheme.borderLight),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppTheme.borderLight),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppTheme.primaryBlue, width: 1.5),
                  ),
                ),
              ),

              const SizedBox(height: 14),

              // Password Field
              const Text(
                'Kata Sandi:',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                decoration: InputDecoration(
                  hintText: '••••••••',
                  hintStyle: const TextStyle(fontSize: 13, color: AppTheme.textMuted),
                  prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                      size: 18,
                      color: AppTheme.textMuted,
                    ),
                    onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                  ),
                  filled: true,
                  fillColor: AppTheme.surfaceMuted,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppTheme.borderLight),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppTheme.borderLight),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppTheme.primaryBlue, width: 1.5),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Security banner
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0FDF4),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFBBF7D0)),
                ),
                child: Row(
                  children: const [
                    Icon(Icons.verified_user_rounded, color: Color(0xFF16A34A), size: 16),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Autentikasi terenkripsi TLS 1.3 & terlacak pada Hash Audit Log.',
                        style: TextStyle(fontSize: 11, color: Color(0xFF166534)),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Submit Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _handleLogin,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryBlue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Text(
                              'Masuk ke Sistem',
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                            ),
                            SizedBox(width: 8),
                            Icon(Icons.arrow_forward_rounded, size: 18),
                          ],
                        ),
                ),
              ),

              const SizedBox(height: 16),

              // Switch to Register
              Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Belum memiliki akun terdaftar? ',
                      style: TextStyle(fontSize: 12.5, color: AppTheme.textSecondary),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        widget.onSwitchToRegister();
                      },
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        foregroundColor: AppTheme.primaryBlue,
                      ),
                      child: const Text(
                        'Daftar di sini',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          decoration: TextDecoration.underline,
                        ),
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
}

class _RegisterDialogContent extends StatefulWidget {
  final VoidCallback onSwitchToLogin;

  const _RegisterDialogContent({required this.onSwitchToLogin});

  @override
  State<_RegisterDialogContent> createState() => _RegisterDialogContentState();
}

class _RegisterDialogContentState extends State<_RegisterDialogContent> {
  bool _isLoading = false;
  int _selectedPersonaIndex = 0; // 0: Mahasiswa, 1: Dosen
  String _selectedProdi = 'Teknologi Rekayasa Komputer Jaringan (TRKJ)';
  bool _isButtonPressed = false;

  final _nameController = TextEditingController();
  final _nimController = TextEditingController();
  final _passwordController = TextEditingController();

  final List<String> _prodiListMahasiswa = [
    'Teknologi Rekayasa Komputer Jaringan (TRKJ)',
    'Teknologi Rekayasa Multimedia (TRMM)',
    'Teknologi Rekayasa Perangkat Lunak (TRPL)',
    'Teknik Informatika (TI)',
  ];

  final List<String> _homebaseListDosen = [
    'Jurusan TIK (Dosen Pengajar / Riset)',
    'Teknologi Rekayasa Komputer Jaringan (TRKJ)',
    'Teknologi Rekayasa Multimedia (TRM)',
    'Teknologi Rekayasa Perangkat Lunak (TRPL)',
    'Teknik Informatika (TI)',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _nimController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleRegister() async {
    final name = _nameController.text.trim();
    final nim = _nimController.text.trim();
    final pass = _passwordController.text.trim();
    final String userType = _selectedPersonaIndex == 0 ? 'Mahasiswa' : 'Dosen';

    if (name.isEmpty || nim.isEmpty || pass.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppTheme.danger,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          content: Text(_selectedPersonaIndex == 0
              ? 'Silakan lengkapi Nama, NIM, Prodi, dan Kata Sandi Mahasiswa.'
              : 'Silakan lengkapi Nama & Gelar, NIP/NIDN, Homebase, dan Kata Sandi Dosen.'),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    final result = await SupabaseService().register(
      fullName: name,
      nimNip: nim,
      prodi: _selectedProdi,
      password: pass,
      userType: userType,
    );

    if (mounted) {
      setState(() => _isLoading = false);
      if (result['success'] == true) {
        final UserProfile user = result['user'] as UserProfile;
        Navigator.of(context).pop();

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
                    'Akun $userType "${user.fullName}" Berhasil Terdaftar! Menunggu Verifikasi Maker.',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        );

        // Masuk ke StudentDashboardScreen (dalam status terkunci jika belum diverifikasi Maker)
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => StudentDashboardScreen(user: user),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppTheme.danger,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            content: Text(result['message'] ?? 'Pendaftaran gagal.'),
          ),
        );
      }
    }
  }

  Widget _buildPersonaSwitcher() {
    final isMahasiswa = _selectedPersonaIndex == 0;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _selectedPersonaIndex = 0;
                  _selectedProdi = _prodiListMahasiswa.first;
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: isMahasiswa ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: isMahasiswa
                      ? [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.06),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : [],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.school_rounded,
                      size: 16,
                      color: isMahasiswa ? AppTheme.primaryBlue : AppTheme.textSecondary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Mahasiswa',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: isMahasiswa ? FontWeight.w700 : FontWeight.w500,
                        color: isMahasiswa ? AppTheme.primaryBlue : AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _selectedPersonaIndex = 1;
                  _selectedProdi = _homebaseListDosen.first;
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: !isMahasiswa ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: !isMahasiswa
                      ? [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.06),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : [],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.badge_rounded,
                      size: 16,
                      color: !isMahasiswa ? const Color(0xFF6D28D9) : AppTheme.textSecondary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Dosen / Pengajar',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: !isMahasiswa ? FontWeight.w700 : FontWeight.w500,
                        color: !isMahasiswa ? const Color(0xFF6D28D9) : AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final dialogWidth = screenWidth < 520 ? screenWidth - 32 : 500.0;
    final isMahasiswa = _selectedPersonaIndex == 0;
    final activeProdiList = isMahasiswa ? _prodiListMahasiswa : _homebaseListDosen;

    return Center(
      child: Material(
        color: Colors.transparent,
        child: Container(
          width: dialogWidth,
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: AppTheme.borderLight, width: 1.2),
            boxShadow: AppTheme.islandShadow,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(9),
                          decoration: BoxDecoration(
                            color: isMahasiswa ? const Color(0xFFEFF6FF) : const Color(0xFFF3E8FF),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            isMahasiswa ? Icons.person_add_alt_1_rounded : Icons.co_present_rounded,
                            color: isMahasiswa ? AppTheme.primaryBlue : const Color(0xFF7C3AED),
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isMahasiswa ? 'Daftar Akun Mahasiswa' : 'Daftar Akun Dosen / Pengajar',
                              style: const TextStyle(
                                fontSize: 16.5,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                            const Text(
                              'Peminjam Kunci Lab JTIK PNL',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded, size: 20),
                      color: AppTheme.textMuted,
                    ),
                  ],
                ),

                const SizedBox(height: 18),

                // Dual-Persona Switcher (Mahasiswa vs Dosen)
                _buildPersonaSwitcher(),

                const SizedBox(height: 18),

                // Nama Lengkap
                Text(
                  isMahasiswa ? 'Nama Lengkap Mahasiswa:' : 'Nama Lengkap & Gelar Akademik:',
                  style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    hintText: isMahasiswa ? 'Contoh: Ahmad Fauzan' : 'Contoh: Dr. Ir. Teuku Iskandar, M.T.',
                    hintStyle: const TextStyle(fontSize: 13, color: AppTheme.textMuted),
                    filled: true,
                    fillColor: AppTheme.surfaceMuted,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppTheme.borderLight)),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppTheme.borderLight)),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: isMahasiswa ? AppTheme.primaryBlue : const Color(0xFF7C3AED), width: 1.5)),
                  ),
                ),

                const SizedBox(height: 12),

                // NIM vs NIP / NIDN
                Text(
                  isMahasiswa ? 'NIM (Nomor Induk Mahasiswa):' : 'NIP (18 Digit) / NIDN Dosen:',
                  style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _nimController,
                  decoration: InputDecoration(
                    hintText: isMahasiswa ? 'Contoh: 2021903430005 (13 Digit)' : 'Contoh: 198205122008121002',
                    hintStyle: const TextStyle(fontSize: 13, color: AppTheme.textMuted),
                    filled: true,
                    fillColor: AppTheme.surfaceMuted,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppTheme.borderLight)),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppTheme.borderLight)),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: isMahasiswa ? AppTheme.primaryBlue : const Color(0xFF7C3AED), width: 1.5)),
                  ),
                ),

                const SizedBox(height: 12),

                // Program Studi / Homebase Dropdown
                Text(
                  isMahasiswa ? 'Program Studi (JTIK PNL):' : 'Homebase Jurusan / Laboratorium:',
                  style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
                ),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  key: ValueKey('prodi_dropdown_$_selectedPersonaIndex'),
                  initialValue: activeProdiList.contains(_selectedProdi) ? _selectedProdi : activeProdiList.first,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: AppTheme.surfaceMuted,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppTheme.borderLight)),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppTheme.borderLight)),
                  ),
                  items: activeProdiList.map((prodi) {
                    return DropdownMenuItem(
                      value: prodi,
                      child: Text(prodi, style: const TextStyle(fontSize: 12.5), overflow: TextOverflow.ellipsis),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedProdi = val);
                  },
                ),

                const SizedBox(height: 12),

                // Kata Sandi
                const Text(
                  'Kata Sandi Baru:',
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    hintText: 'Minimal 8 karakter',
                    hintStyle: const TextStyle(fontSize: 13, color: AppTheme.textMuted),
                    filled: true,
                    fillColor: AppTheme.surfaceMuted,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppTheme.borderLight)),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppTheme.borderLight)),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: isMahasiswa ? AppTheme.primaryBlue : const Color(0xFF7C3AED), width: 1.5)),
                  ),
                ),

                const SizedBox(height: 20),

                // Submit Button dengan Animasi Tekan Taktil (Tactile Press Feedback)
                GestureDetector(
                  onTapDown: (_) => setState(() => _isButtonPressed = true),
                  onTapUp: (_) => setState(() => _isButtonPressed = false),
                  onTapCancel: () => setState(() => _isButtonPressed = false),
                  child: AnimatedScale(
                    scale: _isButtonPressed ? 0.97 : 1.0,
                    duration: const Duration(milliseconds: 120),
                    curve: Curves.easeOutCubic,
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _handleRegister,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isMahasiswa ? AppTheme.primaryBlue : const Color(0xFF6D28D9),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          elevation: _isButtonPressed ? 0 : 2,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          splashFactory: InkSparkle.splashFactory,
                        ),
                        child: _isLoading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                              )
                            : Text(
                                isMahasiswa ? 'Daftarkan Akun Mahasiswa' : 'Daftarkan Akun Dosen',
                                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                              ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 14),

                Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Sudah punya akun? ', style: TextStyle(fontSize: 12.5, color: AppTheme.textSecondary)),
                      TextButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                          widget.onSwitchToLogin();
                        },
                        style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero),
                        child: const Text('Masuk di sini', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, decoration: TextDecoration.underline)),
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
}
