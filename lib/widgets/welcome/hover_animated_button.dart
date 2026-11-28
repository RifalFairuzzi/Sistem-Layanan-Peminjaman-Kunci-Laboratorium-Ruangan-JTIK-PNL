import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class HoverAnimatedButton extends StatefulWidget {
  final VoidCallback onTap;
  final bool isPrimary;
  final String label;
  final IconData icon;

  const HoverAnimatedButton({
    super.key,
    required this.onTap,
    required this.isPrimary,
    required this.label,
    required this.icon,
  });

  @override
  State<HoverAnimatedButton> createState() => _HoverAnimatedButtonState();
}

class _HoverAnimatedButtonState extends State<HoverAnimatedButton>
    with SingleTickerProviderStateMixin {
  bool _isHovered = false;
  late AnimationController _pressCtrl;
  late Animation<double> _pressScale;

  @override
  void initState() {
    super.initState();
    _pressCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
    );
    _pressScale = Tween<double>(begin: 1.0, end: 0.96)
        .animate(CurvedAnimation(parent: _pressCtrl, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _pressCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTapDown: (_) => _pressCtrl.forward(),
        onTapUp: (_) {
          _pressCtrl.reverse();
          widget.onTap();
        },
        onTapCancel: () => _pressCtrl.reverse(),
        child: ScaleTransition(
          scale: _pressScale,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            transform: Matrix4.translationValues(0, _isHovered ? -4 : 0, 0),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 15),
            decoration: BoxDecoration(
              color: widget.isPrimary ? AppTheme.primaryBlue : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: widget.isPrimary
                    ? AppTheme.primaryBlue
                    : (_isHovered
                        ? AppTheme.primaryBlue
                        : AppTheme.borderLight),
                width: 1.4,
              ),
              boxShadow: _isHovered
                  ? [
                      BoxShadow(
                        color: widget.isPrimary
                            ? AppTheme.primaryBlue.withValues(alpha: 0.28)
                            : const Color(0xFF0F172A).withValues(alpha: 0.08),
                        blurRadius: 22,
                        offset: const Offset(0, 8),
                      ),
                    ]
                  : AppTheme.softShadow,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  widget.icon,
                  color: widget.isPrimary ? Colors.white : AppTheme.primaryBlue,
                  size: 18,
                ),
                const SizedBox(width: 10),
                Text(
                  widget.label,
                  style: AppTheme.label(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: widget.isPrimary ? Colors.white : AppTheme.primaryBlue,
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
