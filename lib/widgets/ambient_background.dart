import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class AmbientBackground extends StatefulWidget {
  final Widget child;

  const AmbientBackground({super.key, required this.child});

  @override
  State<AmbientBackground> createState() => _AmbientBackgroundState();
}

class _AmbientBackgroundState extends State<AmbientBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  // Cursor tracking
  Offset? _targetCursor;
  Offset _currentCursor = const Offset(400, 300);
  bool _cursorInside = false;

  // Interactive particles & ripples
  List<_InteractiveParticle>? _particles;
  final List<_ClickRipple> _ripples = [];
  final math.Random _random = math.Random(42);

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _initParticles(Size size) {
    if (_particles != null) return;
    const count = 46;
    _particles = List.generate(count, (index) {
      final hueChoice = index % 3;
      final Color color = hueChoice == 0
          ? const Color(0xFF38BDF8) // Soft Sky Blue
          : hueChoice == 1
              ? const Color(0xFF818CF8) // Soft Periwinkle
              : const Color(0xFF34D399); // Soft Mint Teal

      return _InteractiveParticle(
        x: _random.nextDouble() * size.width,
        y: _random.nextDouble() * size.height,
        vx: (_random.nextDouble() - 0.5) * 0.85,
        vy: (_random.nextDouble() - 0.5) * 0.85,
        radius: 2.2 + _random.nextDouble() * 2.8,
        color: color,
        pulseOffset: _random.nextDouble() * math.pi * 2,
      );
    });
  }

  void _onPointerHover(PointerEvent event) {
    setState(() {
      _targetCursor = event.position;
      _cursorInside = true;
    });
  }

  void _onPointerDown(PointerDownEvent event) {
    setState(() {
      _targetCursor = event.position;
      _ripples.add(_ClickRipple(
        center: event.position,
        startTime: DateTime.now(),
      ));
      // Keep at most 6 concurrent ripples for top performance
      if (_ripples.length > 6) {
        _ripples.removeAt(0);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerHover: _onPointerHover,
      onPointerMove: _onPointerHover,
      onPointerDown: _onPointerDown,
      child: MouseRegion(
        onExit: (_) => setState(() => _cursorInside = false),
        child: Stack(
          children: [
            // Base Light Canvas Color
            Container(color: AppTheme.background),

            // Animated Ambient Layer + Interactive Cursor Canvas
            Positioned.fill(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final size = Size(constraints.maxWidth, constraints.maxHeight);
                  _initParticles(size);

                  return AnimatedBuilder(
                    animation: _controller,
                    builder: (context, _) {
                      // Smooth spring/lerp cursor for silky motion
                      if (_targetCursor != null) {
                        _currentCursor = Offset(
                          _currentCursor.dx + (_targetCursor!.dx - _currentCursor.dx) * 0.08,
                          _currentCursor.dy + (_targetCursor!.dy - _currentCursor.dy) * 0.08,
                        );
                      } else {
                        // Gentle autonomous ambient motion if no cursor yet
                        final t = _controller.value * 2 * math.pi;
                        _currentCursor = Offset(
                          size.width * 0.5 + math.cos(t * 0.6) * 120,
                          size.height * 0.35 + math.sin(t * 0.8) * 80,
                        );
                      }

                      // Update particle physics
                      if (_particles != null) {
                        for (final p in _particles!) {
                          p.update(size, _currentCursor, _cursorInside);
                        }
                      }

                      // Clean up expired ripples (> 900ms)
                      final now = DateTime.now();
                      _ripples.removeWhere((r) =>
                          now.difference(r.startTime).inMilliseconds > 900);

                      return CustomPaint(
                        painter: _InteractiveCanvasPainter(
                          time: _controller.value * 2 * math.pi,
                          cursor: _currentCursor,
                          cursorInside: _cursorInside,
                          particles: _particles ?? [],
                          ripples: List.from(_ripples),
                        ),
                        size: Size.infinite,
                      );
                    },
                  );
                },
              ),
            ),

            // Subtle Geometric Dot Matrix
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(
                  painter: _DotMatrixPainter(),
                  size: Size.infinite,
                ),
              ),
            ),

            // Interactive Forefront Child
            widget.child,
          ],
        ),
      ),
    );
  }
}

class _InteractiveParticle {
  double x;
  double y;
  double vx;
  double vy;
  final double radius;
  final Color color;
  final double pulseOffset;

  _InteractiveParticle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.radius,
    required this.color,
    required this.pulseOffset,
  });

  void update(Size size, Offset cursor, bool cursorActive) {
    x += vx;
    y += vy;

    // Wrap around screen boundaries with margin
    if (x < -20) x = size.width + 20;
    if (x > size.width + 20) x = -20;
    if (y < -20) y = size.height + 20;
    if (y > size.height + 20) y = -20;

    // Interactive cursor gravitational pull / elastic push
    if (cursorActive) {
      final dx = cursor.dx - x;
      final dy = cursor.dy - y;
      final dist = math.sqrt(dx * dx + dy * dy);

      if (dist < 180 && dist > 1) {
        // Gentle magnetic attraction with slight spring
        final force = (180 - dist) / 180 * 0.45;
        x += (dx / dist) * force;
        y += (dy / dist) * force;
      }
    }
  }
}

class _ClickRipple {
  final Offset center;
  final DateTime startTime;

  _ClickRipple({required this.center, required this.startTime});
}

class _InteractiveCanvasPainter extends CustomPainter {
  final double time;
  final Offset cursor;
  final bool cursorInside;
  final List<_InteractiveParticle> particles;
  final List<_ClickRipple> ripples;

  _InteractiveCanvasPainter({
    required this.time,
    required this.cursor,
    required this.cursorInside,
    required this.particles,
    required this.ripples,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // ──────────────────────────────────────────────
    // 1. Parallax Soft Ambient Floating Orbs (Clean Light)
    // ──────────────────────────────────────────────
    final parallaxX = (cursor.dx / (w > 0 ? w : 1) - 0.5) * 35;
    final parallaxY = (cursor.dy / (h > 0 ? h : 1) - 0.5) * 35;

    // Orb 1: Soft Sky Blue (Top Right drifting + Parallax)
    final dx1 = w * 0.78 + math.sin(time) * 45 - parallaxX;
    final dy1 = h * 0.22 + math.cos(time * 0.8) * 35 - parallaxY;
    final paint1 = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFBAE6FD).withValues(alpha: 0.32),
          const Color(0xFFBAE6FD).withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromCircle(center: Offset(dx1, dy1), radius: 340));
    canvas.drawCircle(Offset(dx1, dy1), 340, paint1);

    // Orb 2: Soft Royal Indigo (Top Left drifting + Parallax)
    final dx2 = w * 0.16 + math.cos(time * 0.6) * 40 - parallaxX * 1.2;
    final dy2 = h * 0.38 + math.sin(time * 0.7) * 40 - parallaxY * 1.2;
    final paint2 = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFE0E7FF).withValues(alpha: 0.38),
          const Color(0xFFE0E7FF).withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromCircle(center: Offset(dx2, dy2), radius: 380));
    canvas.drawCircle(Offset(dx2, dy2), 380, paint2);

    // Orb 3: Soft Mint Emerald (Bottom Center drifting)
    final dx3 = w * 0.52 + math.sin(time * 0.5) * 55 + parallaxX * 0.8;
    final dy3 = h * 0.88 + math.cos(time * 0.5) * 30 + parallaxY * 0.8;
    final paint3 = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFD1FAE5).withValues(alpha: 0.28),
          const Color(0xFFD1FAE5).withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromCircle(center: Offset(dx3, dy3), radius: 420));
    canvas.drawCircle(Offset(dx3, dy3), 420, paint3);

    // ──────────────────────────────────────────────
    // 2. Interactive Cursor Halo Spotlight (Soothing fluid glow)
    // ──────────────────────────────────────────────
    if (cursorInside) {
      final cursorHaloPaint = Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFF93C5FD).withValues(alpha: 0.22),
            const Color(0xFFBAE6FD).withValues(alpha: 0.10),
            const Color(0xFFBAE6FD).withValues(alpha: 0.0),
          ],
          stops: const [0.0, 0.45, 1.0],
        ).createShader(Rect.fromCircle(center: cursor, radius: 220));
      canvas.drawCircle(cursor, 220, cursorHaloPaint);
    }

    // ──────────────────────────────────────────────
    // 3. Interactive Constellation Lines (Node to Node & Node to Cursor)
    // ──────────────────────────────────────────────
    final linePaint = Paint()
      ..strokeWidth = 1.1
      ..style = PaintingStyle.stroke;

    const maxLineDist = 110.0;
    const maxCursorDist = 160.0;

    // Connect particles to each other when close
    for (int i = 0; i < particles.length; i++) {
      final p1 = particles[i];
      for (int j = i + 1; j < particles.length; j++) {
        final p2 = particles[j];
        final dx = p1.x - p2.x;
        final dy = p1.y - p2.y;
        final dist = math.sqrt(dx * dx + dy * dy);

        if (dist < maxLineDist) {
          final alpha = (1.0 - (dist / maxLineDist)) * 0.22;
          linePaint.color = const Color(0xFF38BDF8).withValues(alpha: alpha);
          canvas.drawLine(Offset(p1.x, p1.y), Offset(p2.x, p2.y), linePaint);
        }
      }

      // Connect particle to Cursor if nearby
      if (cursorInside) {
        final cdx = cursor.dx - p1.x;
        final cdy = cursor.dy - p1.y;
        final cdist = math.sqrt(cdx * cdx + cdy * cdy);

        if (cdist < maxCursorDist) {
          final cursorLineAlpha = (1.0 - (cdist / maxCursorDist)) * 0.42;
          linePaint.color = p1.color.withValues(alpha: cursorLineAlpha);
          linePaint.strokeWidth = 1.35;
          canvas.drawLine(Offset(p1.x, p1.y), cursor, linePaint);
        }
      }
    }

    // ──────────────────────────────────────────────
    // 4. Render Particle Nodes with soft pulse glow
    // ──────────────────────────────────────────────
    for (final p in particles) {
      final pulse = math.sin(time * 2 + p.pulseOffset) * 0.5 + 0.5;
      final currentRadius = p.radius + pulse * 1.2;

      // Outer soft glow ring
      final glowPaint = Paint()
        ..color = p.color.withValues(alpha: 0.18 + pulse * 0.12)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(p.x, p.y), currentRadius * 2.2, glowPaint);

      // Inner solid core node
      final corePaint = Paint()
        ..color = p.color.withValues(alpha: 0.65 + pulse * 0.25)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(p.x, p.y), currentRadius, corePaint);
    }

    // ──────────────────────────────────────────────
    // 5. Interactive Click Ripple Shockwaves
    // ──────────────────────────────────────────────
    final now = DateTime.now();
    for (final ripple in ripples) {
      final elapsedMs = now.difference(ripple.startTime).inMilliseconds;
      if (elapsedMs < 900) {
        final progress = elapsedMs / 900.0;
        final rippleRadius = progress * 130.0;
        final rippleAlpha = (1.0 - progress) * 0.35;

        final ripplePaint = Paint()
          ..color = const Color(0xFF0284C7).withValues(alpha: rippleAlpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0 * (1.0 - progress);

        canvas.drawCircle(ripple.center, rippleRadius, ripplePaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _InteractiveCanvasPainter oldDelegate) => true;
}

class _DotMatrixPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF94A3B8).withValues(alpha: 0.055)
      ..style = PaintingStyle.fill;

    const step = 38.0;
    for (double x = 19; x < size.width; x += step) {
      for (double y = 19; y < size.height; y += step) {
        canvas.drawCircle(Offset(x, y), 1.1, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
