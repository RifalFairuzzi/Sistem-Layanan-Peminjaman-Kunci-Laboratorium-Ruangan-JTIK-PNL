import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../animated_widgets.dart';

class WelcomeFooter extends StatelessWidget {
  const WelcomeFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return FadeSlideIn(
      delay: const Duration(milliseconds: 800),
      child: Column(
        children: [
          const Divider(height: 1, color: AppTheme.borderLight),
          const SizedBox(height: 28),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.shield_rounded,
                size: 16,
                color: AppTheme.primaryBlue,
              ),
              const SizedBox(width: 8),
              Text(
                'Sistem Layanan Peminjaman Kunci Laboratorium & Ruangan',
                style: AppTheme.label(
                  fontSize: 13,
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Jurusan Teknologi Informasi dan Komputer — Politeknik Negeri Lhokseumawe',
            style: AppTheme.label(fontSize: 12, color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 4),
          Text(
            'Jl. Banda Aceh - Medan Km. 280.3 Buketrata, Lhokseumawe, Aceh 24301',
            style: AppTheme.label(fontSize: 11, color: AppTheme.textMuted),
          ),
        ],
      ),
    );
  }
}
