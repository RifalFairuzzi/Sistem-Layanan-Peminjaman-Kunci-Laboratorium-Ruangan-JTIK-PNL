import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Widget yang masuk dari bawah/atas/kiri/kanan dengan fade
/// [delay] mengatur jeda antar elemen untuk efek staggered
class FadeSlideIn extends StatefulWidget {
  final Widget child;
  final Duration delay;
  final Duration duration;
  final Offset beginOffset;

  const FadeSlideIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 700),
    this.beginOffset = const Offset(0, 0.08),
  });

  @override
  State<FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<FadeSlideIn>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fade;
  late Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: widget.duration);
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _slide = Tween<Offset>(begin: widget.beginOffset, end: Offset.zero)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));

    Future.delayed(widget.delay, () {
      if (mounted) _ctrl.forward();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(position: _slide, child: widget.child),
    );
  }
}

/// Typewriter teks — huruf muncul satu per satu
class TypewriterText extends StatefulWidget {
  final String text;
  final TextStyle style;
  final TextAlign textAlign;
  final Duration charDelay;
  final Duration startDelay;

  const TypewriterText({
    super.key,
    required this.text,
    required this.style,
    this.textAlign = TextAlign.center,
    this.charDelay = const Duration(milliseconds: 32),
    this.startDelay = const Duration(milliseconds: 200),
  });

  @override
  State<TypewriterText> createState() => _TypewriterTextState();
}

class _TypewriterTextState extends State<TypewriterText> {
  int _visibleLength = 0;

  @override
  void initState() {
    super.initState();
    Future.delayed(widget.startDelay, _typeNext);
  }

  void _typeNext() {
    if (!mounted) return;
    if (_visibleLength < widget.text.length) {
      setState(() => _visibleLength++);
      Future.delayed(widget.charDelay, _typeNext);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      widget.text.substring(0, _visibleLength),
      style: widget.style,
      textAlign: widget.textAlign,
    );
  }
}

/// Shimmer sweep teks (gradient bergerak kiri→kanan)
class ShimmerText extends StatefulWidget {
  final String text;
  final TextStyle style;
  final TextAlign textAlign;
  final List<Color> shimmerColors;

  const ShimmerText({
    super.key,
    required this.text,
    required this.style,
    this.textAlign = TextAlign.center,
    this.shimmerColors = const [
      Color(0xFF1E3A8A),
      Color(0xFF2563EB),
      Color(0xFF0284C7),
      Color(0xFF1E3A8A),
    ],
  });

  @override
  State<ShimmerText> createState() => _ShimmerTextState();
}

class _ShimmerTextState extends State<ShimmerText>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
    _anim = Tween<double>(begin: -1.0, end: 2.0)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (context, _) {
        return ShaderMask(
          shaderCallback: (bounds) {
            return LinearGradient(
              colors: widget.shimmerColors,
              stops: const [0.0, 0.4, 0.6, 1.0],
              begin: Alignment(_anim.value - 1, 0),
              end: Alignment(_anim.value + 1, 0),
            ).createShader(bounds);
          },
          blendMode: BlendMode.srcIn,
          child: Text(
            widget.text,
            style: widget.style,
            textAlign: widget.textAlign,
          ),
        );
      },
    );
  }
}

/// Pulsing scale widget untuk elemen yang ingin menarik perhatian
class PulseWidget extends StatefulWidget {
  final Widget child;
  final double minScale;
  final double maxScale;
  final Duration duration;

  const PulseWidget({
    super.key,
    required this.child,
    this.minScale = 0.97,
    this.maxScale = 1.03,
    this.duration = const Duration(milliseconds: 1600),
  });

  @override
  State<PulseWidget> createState() => _PulseWidgetState();
}

class _PulseWidgetState extends State<PulseWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: widget.duration)
      ..repeat(reverse: true);
    _scale = Tween<double>(begin: widget.minScale, end: widget.maxScale)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(scale: _scale, child: widget.child);
  }
}

/// Floating Y-axis hover animation (bobbing up/down)
class FloatWidget extends StatefulWidget {
  final Widget child;
  final double amplitude;
  final Duration duration;
  final Duration delay;

  const FloatWidget({
    super.key,
    required this.child,
    this.amplitude = 6.0,
    this.duration = const Duration(milliseconds: 2400),
    this.delay = Duration.zero,
  });

  @override
  State<FloatWidget> createState() => _FloatWidgetState();
}

class _FloatWidgetState extends State<FloatWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _offset;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: widget.duration);
    _offset = Tween<double>(begin: 0, end: widget.amplitude)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));

    Future.delayed(widget.delay, () {
      if (mounted) _ctrl.repeat(reverse: true);
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _offset,
      builder: (_, child) => Transform.translate(
        offset: Offset(0, _offset.value),
        child: child,
      ),
      child: widget.child,
    );
  }
}

/// Kartu fitur dengan enter/exit pop animasi
class AnimatedFeatureChip extends StatefulWidget {
  final IconData icon;
  final String label;
  final Color color;
  final Color bgColor;
  final Duration delay;

  const AnimatedFeatureChip({
    super.key,
    required this.icon,
    required this.label,
    required this.color,
    required this.bgColor,
    this.delay = Duration.zero,
  });

  @override
  State<AnimatedFeatureChip> createState() => _AnimatedFeatureChipState();
}

class _AnimatedFeatureChipState extends State<AnimatedFeatureChip>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;
  late Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _scale = Tween<double>(begin: 0.75, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut),
    );
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);

    Future.delayed(widget.delay, () {
      if (mounted) _ctrl.forward();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: ScaleTransition(
        scale: _scale,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            color: widget.bgColor,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: widget.color.withValues(alpha: 0.22)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(widget.icon, color: widget.color, size: 16),
              const SizedBox(width: 7),
              Text(widget.label, style: AppTheme.label(color: widget.color, fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Gradient border badge yang berputar
class SpinningGradientBadge extends StatefulWidget {
  final String text;
  final Duration duration;

  const SpinningGradientBadge({
    super.key,
    required this.text,
    this.duration = const Duration(seconds: 4),
  });

  @override
  State<SpinningGradientBadge> createState() => _SpinningGradientBadgeState();
}

class _SpinningGradientBadgeState extends State<SpinningGradientBadge>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: widget.duration)..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, child) => Container(
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: SweepGradient(
            colors: const [
              Color(0xFF1E3A8A),
              Color(0xFF93C5FD),
              Color(0xFF1E3A8A),
            ],
            transform: GradientRotation(_ctrl.value * 6.28318),
          ),
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
          decoration: BoxDecoration(
            color: const Color(0xFFEFF6FF),
            borderRadius: BorderRadius.circular(20),
          ),
          child: child,
        ),
      ),
      child: Text(
        widget.text,
        style: AppTheme.label(
          fontSize: 13,
          fontWeight: FontWeight.w800,
          color: AppTheme.primaryBlue,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}
