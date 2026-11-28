import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../models/user_profile.dart';
import '../../screens/super_admin_dashboard_screen.dart';

class StudentGreetingCard extends StatelessWidget {
  final UserProfile user;
  final bool isMobile;
  final VoidCallback onBorrowKeyTap;
  final VoidCallback onLogoutTap;

  const StudentGreetingCard({
    super.key,
    required this.user,
    required this.isMobile,
    required this.onBorrowKeyTap,
    required this.onLogoutTap,
  });

  @override
  Widget build(BuildContext context) {
    final isSuperAdminUser =
        user.role == 'ADMIN' || user.nimNip == '197404242002121001';

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 20 : 28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.borderLight, width: 1.2),
        boxShadow: AppTheme.cardShadow,
      ),
      child: isMobile
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildUserInfo(isSuperAdminUser),
                const SizedBox(height: 18),
                _buildActionButtons(context, isSuperAdminUser),
              ],
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _buildUserInfo(isSuperAdminUser),
                _buildActionButtons(context, isSuperAdminUser),
              ],
            ),
    );
  }

  Widget _buildUserInfo(bool isSuperAdminUser) {
    return Row(
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppTheme.primaryBlue, Color(0xFF0284C7)],
            ),
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primaryBlue.withValues(alpha: 0.25),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Center(
            child: Text(
              user.fullName.isNotEmpty
                  ? user.fullName[0].toUpperCase()
                  : 'M',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Halo, ${user.fullName}!',
                  style: AppTheme.cardTitle(fontSize: 18),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: isSuperAdminUser
                        ? const Color(0xFFFEF3C7)
                        : const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isSuperAdminUser
                          ? const Color(0xFFFDE68A)
                          : const Color(0xFFBFDBFE),
                    ),
                  ),
                  child: Text(
                    isSuperAdminUser
                        ? 'Ketua Jurusan TIK (Super Admin)'
                        : 'Mahasiswa (Peminjam)',
                    style: AppTheme.label(
                      fontSize: 10.5,
                      color: isSuperAdminUser
                          ? const Color(0xFFB45309)
                          : AppTheme.primaryBlue,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'NIP/NIM: ${user.nimNip} • ${user.prodi}',
              style: AppTheme.body(fontSize: 12.5),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context, bool isSuperAdminUser) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isSuperAdminUser) ...[
          ElevatedButton.icon(
            onPressed: () {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder: (_) => SuperAdminDashboardScreen(user: user),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFEF3C7),
              foregroundColor: const Color(0xFFB45309),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              side: const BorderSide(color: Color(0xFFFDE68A)),
              elevation: 0,
            ),
            icon: const Icon(Icons.shield_rounded, size: 18),
            label: const Text(
              'Dashboard Super Admin (Kajur)',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
            ),
          ),
          const SizedBox(width: 8),
        ],
        ElevatedButton.icon(
          onPressed: onBorrowKeyTap,
          style: ElevatedButton.styleFrom(
            backgroundColor: user.isVerified
                ? AppTheme.primaryBlue
                : const Color(0xFFD97706),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            elevation: 0,
          ),
          icon: Icon(
            user.isVerified ? Icons.add_rounded : Icons.lock_outline_rounded,
            size: 18,
          ),
          label: Text(
            user.isVerified ? 'Pinjam Kunci' : 'Akun Terkunci (Pending)',
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
          ),
        ),
        const SizedBox(width: 10),
        IconButton(
          onPressed: onLogoutTap,
          tooltip: 'Keluar Akun',
          icon: const Icon(Icons.logout_rounded,
              color: AppTheme.danger, size: 20),
          style: IconButton.styleFrom(
            backgroundColor: const Color(0xFFFEF2F2),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ],
    );
  }
}
