import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class SuperAdminLabTab extends StatelessWidget {
  final List<Map<String, dynamic>> labs;
  final bool isMobile;

  const SuperAdminLabTab({
    super.key,
    required this.labs,
    required this.isMobile,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Inventaris Laboratorium & Ruangan Jurusan TIK',
                  style: AppTheme.sectionTitle(fontSize: 17),
                ),
                Text(
                  'Pengawasan ketersediaan ruangan, peminjaman aktif, dan pemeliharaan fasilitas.',
                  style: AppTheme.body(fontSize: 12.5),
                ),
              ],
            ),
            ElevatedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    backgroundColor: AppTheme.primaryBlue,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                    content: const Text(
                      'Sinkronisasi Status Lab dengan Supabase rooms_keys berhasil.',
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryBlue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              ),
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: const Text('Refresh Lab'),
            ),
          ],
        ),
        const SizedBox(height: 18),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: isMobile
                ? 1
                : (MediaQuery.of(context).size.width < 1100 ? 2 : 3),
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
            childAspectRatio: 2.1,
          ),
          itemCount: labs.length,
          itemBuilder: (ctx, idx) {
            final lab = labs[idx];
            final bool isAvailable = lab['status'] == 'AVAILABLE';
            final bool isInUse = lab['status'] == 'IN_USE';

            return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isInUse
                      ? const Color(0xFFFDE68A)
                      : (isAvailable
                          ? AppTheme.borderLight
                          : const Color(0xFFFECACA)),
                  width: isInUse ? 1.5 : 1.0,
                ),
                boxShadow: AppTheme.cardShadow,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          lab['code'] as String,
                          style: AppTheme.mono(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.primaryBlue,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: isAvailable
                              ? AppTheme.successLight
                              : isInUse
                                  ? const Color(0xFFFEF3C7)
                                  : const Color(0xFFFEE2E2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          isAvailable
                              ? 'Tersedia'
                              : isInUse
                                  ? 'Dipinjam'
                                  : 'Maintenance',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: isAvailable
                                ? const Color(0xFF166534)
                                : isInUse
                                    ? const Color(0xFFB45309)
                                    : const Color(0xFF991B1B),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        lab['name'] as String,
                        style: AppTheme.cardTitle(fontSize: 13.5),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${lab['floor']} • Kapasitas: ${lab['capacity']}',
                        style: AppTheme.label(
                            fontSize: 11, color: AppTheme.textSecondary),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        isInUse
                            ? 'Peminjam: ${lab['borrower']}'
                            : 'Siap Pakai PBM',
                        style: AppTheme.label(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: isInUse
                              ? const Color(0xFFB45309)
                              : AppTheme.textMuted,
                        ),
                      ),
                      Icon(
                        Icons.vpn_key_rounded,
                        size: 16,
                        color: isAvailable
                            ? AppTheme.success
                            : AppTheme.textMuted,
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}
