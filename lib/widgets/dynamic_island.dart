import 'dart:async';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/roster_status_helper.dart';

class DynamicIslandWidget extends StatefulWidget {
  final VoidCallback onLoginTap;
  final VoidCallback onRegisterTap;
  final VoidCallback onExploreLabsTap;
  final VoidCallback? onRosterTap;

  const DynamicIslandWidget({
    super.key,
    required this.onLoginTap,
    required this.onRegisterTap,
    required this.onExploreLabsTap,
    this.onRosterTap,
  });

  @override
  State<DynamicIslandWidget> createState() => _DynamicIslandWidgetState();
}

class _DynamicIslandWidgetState extends State<DynamicIslandWidget>
    with SingleTickerProviderStateMixin {
  bool _isExpanded = false;
  bool _isHovered = false;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  Timer? _tickerTimer;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.85, end: 1.25).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Refresh realtime status periodic every 30 seconds
    _tickerTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tickerTimer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 700;

    final targetWidth = _isExpanded
        ? (isMobile ? screenWidth - 32 : 600.0)
        : (isMobile ? screenWidth - 36 : 490.0);

    return Align(
      alignment: Alignment.topCenter,
      child: Padding(
        padding: const EdgeInsets.only(top: 18),
        child: MouseRegion(
          onEnter: (_) => setState(() => _isHovered = true),
          onExit: (_) => setState(() => _isHovered = false),
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: () {
              setState(() {
                _isExpanded = !_isExpanded;
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeOutCubic,
              width: targetWidth,
              padding: EdgeInsets.symmetric(
                horizontal: _isExpanded ? 22 : 16,
                vertical: _isExpanded ? 18 : 10,
              ),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.96),
                borderRadius: BorderRadius.circular(_isExpanded ? 24 : 40),
                border: Border.all(
                  color: _isHovered
                      ? AppTheme.primaryBlue.withValues(alpha: 0.35)
                      : AppTheme.borderLight,
                  width: _isHovered ? 1.5 : 1.2,
                ),
                boxShadow: _isHovered ? AppTheme.islandShadow : AppTheme.cardShadow,
              ),
              child: AnimatedCrossFade(
                duration: const Duration(milliseconds: 280),
                crossFadeState: _isExpanded
                    ? CrossFadeState.showSecond
                    : CrossFadeState.showFirst,
                firstChild: _buildCompactView(isMobile),
                secondChild: _buildExpandedView(isMobile),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCompactView(bool isMobile) {
    final occupancy = RosterStatusHelper.getLiveRoomsOccupancySummary();
    final totalRooms = occupancy['total'] ?? 41;
    final availableRooms = occupancy['available'] ?? 41;
    final inClassRooms = occupancy['inClass'] ?? 0;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Left: Shield Badge + Label
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFBFDBFE), width: 1),
              ),
              child: const Icon(
                Icons.security_rounded,
                color: AppTheme.primaryBlue,
                size: 15,
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'JTIK PNL Security Gate',
                  style: AppTheme.label(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                    letterSpacing: -0.2,
                  ),
                ),
                Text(
                  'Maker-Checker • TLS 1.3 • $totalRooms Ruang Terhubung',
                  style: AppTheme.label(fontSize: 10, color: AppTheme.textSecondary),
                ),
              ],
            ),
          ],
        ),

        // Right: Live Status Pill with Pulse
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: inClassRooms > 0 ? const Color(0xFFEFF6FF) : AppTheme.successLight,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: inClassRooms > 0 ? const Color(0xFFBFDBFE) : const Color(0xFFA7F3D0),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ScaleTransition(
                    scale: _pulseAnimation,
                    child: Container(
                      width: 6.5,
                      height: 6.5,
                      decoration: BoxDecoration(
                        color: inClassRooms > 0 ? const Color(0xFF0284C7) : AppTheme.success,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    inClassRooms > 0
                        ? '$availableRooms Siap • $inClassRooms Kuliah'
                        : '$availableRooms Ruangan Siap',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: inClassRooms > 0 ? const Color(0xFF1E40AF) : const Color(0xFF065F46),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              color: AppTheme.textMuted,
              size: 18,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildExpandedView(bool isMobile) {
    final now = DateTime.now().toLocal();
    final todayDay = RosterStatusHelper.getTodayIndoDay(now);
    final timeStr = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')} WIB';

    final occupancy = RosterStatusHelper.getLiveRoomsOccupancySummary();
    final totalRooms = occupancy['total'] ?? 41;
    final availableRooms = occupancy['available'] ?? 41;
    final inClassRooms = occupancy['inClass'] ?? 0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Top Header of Expanded HUD
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryBlue,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.shield_outlined,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pusat Kendali Keamanan & Layanan',
                      style: AppTheme.label(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    Text(
                      'Jurusan TIK PNL • Live Sync Semester Gasal 2026/2027',
                      style: AppTheme.label(fontSize: 11.5, color: AppTheme.textSecondary),
                    ),
                  ],
                ),
              ],
            ),
            IconButton(
              onPressed: () => setState(() => _isExpanded = false),
              icon: const Icon(Icons.close_rounded, size: 20),
              color: AppTheme.textMuted,
              splashRadius: 18,
            ),
          ],
        ),

        const SizedBox(height: 14),

        // Live Clock & Status Strip
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.borderLight),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: inClassRooms > 0 ? const Color(0xFF0284C7) : AppTheme.success,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 7),
                  Text(
                    'Realtime Sync: $todayDay, $timeStr',
                    style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppTheme.textPrimary),
                  ),
                ],
              ),
              Text(
                '$totalRooms Fasilitas Terpantau',
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.primaryBlue),
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // 4 Indicator Metrics inside Expanded
        if (isMobile)
          Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: _buildMetricTile(
                      icon: Icons.meeting_room_rounded,
                      title: '$availableRooms Siap',
                      subtitle: 'Bebas Jadwal PBM',
                      color: const Color(0xFF059669),
                      bgColor: const Color(0xFFECFDF5),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildMetricTile(
                      icon: Icons.menu_book_rounded,
                      title: '$inClassRooms Kuliah',
                      subtitle: inClassRooms > 0 ? 'PBM Berlangsung' : 'Bebas Sesi',
                      color: inClassRooms > 0 ? const Color(0xFFDC2626) : const Color(0xFF0284C7),
                      bgColor: inClassRooms > 0 ? const Color(0xFFFEF2F2) : const Color(0xFFF0F9FF),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _buildMetricTile(
                      icon: Icons.verified_user_rounded,
                      title: 'Maker-Checker',
                      subtitle: '2 Petugas Siaga',
                      color: AppTheme.cobaltBlue,
                      bgColor: const Color(0xFFEFF6FF),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildMetricTile(
                      icon: Icons.enhanced_encryption_rounded,
                      title: 'SHA-256 Ledger',
                      subtitle: 'TLS 1.3 Active',
                      color: AppTheme.tealAccent,
                      bgColor: const Color(0xFFF0FDFA),
                    ),
                  ),
                ],
              ),
            ],
          )
        else
          Row(
            children: [
              Expanded(
                child: _buildMetricTile(
                  icon: Icons.meeting_room_rounded,
                  title: '$availableRooms Ruang Siap',
                  subtitle: 'Bebas Jadwal PBM',
                  color: const Color(0xFF059669),
                  bgColor: const Color(0xFFECFDF5),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMetricTile(
                  icon: Icons.menu_book_rounded,
                  title: '$inClassRooms Kuliah',
                  subtitle: inClassRooms > 0 ? 'PBM Berlangsung' : 'Sesi Bebas/Selesai',
                  color: inClassRooms > 0 ? const Color(0xFFDC2626) : const Color(0xFF0284C7),
                  bgColor: inClassRooms > 0 ? const Color(0xFFFEF2F2) : const Color(0xFFF0F9FF),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMetricTile(
                  icon: Icons.verified_user_rounded,
                  title: 'Maker-Checker',
                  subtitle: '2 Petugas Siaga',
                  color: AppTheme.cobaltBlue,
                  bgColor: const Color(0xFFEFF6FF),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMetricTile(
                  icon: Icons.enhanced_encryption_rounded,
                  title: 'SHA-256 Ledger',
                  subtitle: 'TLS 1.3 Active',
                  color: AppTheme.tealAccent,
                  bgColor: const Color(0xFFF0FDFA),
                ),
              ),
            ],
          ),

        const SizedBox(height: 16),

        // Action Buttons Row inside Expanded
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {
                  setState(() => _isExpanded = false);
                  if (widget.onRosterTap != null) {
                    widget.onRosterTap!();
                  } else {
                    widget.onExploreLabsTap();
                  }
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.primaryBlue,
                  backgroundColor: const Color(0xFFEFF6FF),
                  side: const BorderSide(color: Color(0xFFBFDBFE)),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.calendar_month_rounded, size: 16),
                label: const Text(
                  'Roster & Lab Realtime',
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () {
                  setState(() => _isExpanded = false);
                  widget.onLoginTap();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryBlue,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.login_rounded, size: 16),
                label: const Text(
                  'Masuk ke Sistem',
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMetricTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required Color bgColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(height: 6),
          Text(title,
              style: AppTheme.label(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: color)),
          Text(subtitle,
              style: AppTheme.label(fontSize: 10, color: AppTheme.textSecondary),
              maxLines: 1,
              overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}
