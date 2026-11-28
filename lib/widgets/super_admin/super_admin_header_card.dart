import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../models/user_profile.dart';
import '../../screens/maker_dashboard_screen.dart';
import '../../screens/checker_dashboard_screen.dart';

class SuperAdminHeaderCard extends StatelessWidget {
  final UserProfile user;
  final bool isMobile;
  final VoidCallback onSwitchToStudent;
  final VoidCallback onLogout;

  const SuperAdminHeaderCard({
    super.key,
    required this.user,
    required this.isMobile,
    required this.onSwitchToStudent,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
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
                user.fullName.isNotEmpty ? user.fullName[0].toUpperCase() : 'K',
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
                        user.fullName,
                        style: AppTheme.heroTitle(fontSize: isMobile ? 18 : 22),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 3.5),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF3C7),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFFFDE68A)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(Icons.workspace_premium_rounded,
                              size: 14, color: Color(0xFFB45309)),
                          SizedBox(width: 4),
                          Text(
                            'Ketua Jurusan TIK',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFFB45309),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'NIP: ${user.nimNip} • Jurusan Teknologi Informasi & Komputer, Politeknik Negeri Lhokseumawe',
                  style: AppTheme.label(
                      fontSize: 12.5, color: AppTheme.textSecondary),
                ),
              ],
            ),
          ),

          // Action buttons: Mode Switcher untuk fleksibilitas Kajur
          if (!isMobile) ...[
            OutlinedButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                    builder: (_) => MakerDashboardScreen(user: user)),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFF93C5FD)),
                foregroundColor: AppTheme.primaryBlue,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              ),
              icon: const Icon(Icons.support_agent_rounded, size: 16),
              label: const Text('Mode Loket (Maker)',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 11.5)),
            ),
            const SizedBox(width: 6),
            OutlinedButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                    builder: (_) => CheckerDashboardScreen(user: user)),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFF86EFAC)),
                foregroundColor: const Color(0xFF166534),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              ),
              icon: const Icon(Icons.vpn_key_rounded, size: 16),
              label: const Text('Mode Kunci (Checker)',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 11.5)),
            ),
            const SizedBox(width: 6),
            OutlinedButton.icon(
              onPressed: onSwitchToStudent,
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFFCBD5E1)),
                foregroundColor: AppTheme.textSecondary,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              ),
              icon: const Icon(Icons.school_rounded, size: 16),
              label: const Text('Mode Peminjam',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 11.5)),
            ),
            const SizedBox(width: 8),
            IconButton(
              onPressed: onLogout,
              icon: const Icon(Icons.logout_rounded, color: AppTheme.danger),
              tooltip: 'Keluar Akun',
            ),
          ],
        ],
      ),
    );
  }
}
