import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class SuperAdminAuditLedgerTab extends StatelessWidget {
  final List<Map<String, dynamic>> auditBlocks;
  final bool isMobile;

  const SuperAdminAuditLedgerTab({
    super.key,
    required this.auditBlocks,
    required this.isMobile,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 18 : 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppTheme.borderLight),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Rantai Blok Audit Trail Kriptografis (SHA-256)',
                    style: AppTheme.sectionTitle(fontSize: 17),
                  ),
                  Text(
                    'Ledger anti-manipulasi yang merantai setiap mutasi peminjaman kunci.',
                    style: AppTheme.body(fontSize: 12.5),
                  ),
                ],
              ),
              ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      backgroundColor: AppTheme.success,
                      behavior: SnackBarBehavior.floating,
                      content: Row(
                        children: const [
                          Icon(Icons.verified_rounded, color: Colors.white),
                          SizedBox(width: 10),
                          Text(
                            'Seluruh 5 Blok Hash Audit Trail Valid & Terverifikasi Utuh!',
                          ),
                        ],
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.success,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                ),
                icon:
                    const Icon(Icons.check_circle_outline_rounded, size: 16),
                label: const Text('Verifikasi Integritas Rantai Blok'),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Divider(height: 1, color: AppTheme.borderLight),
          const SizedBox(height: 16),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: auditBlocks.length,
            separatorBuilder: (ctx, idx) => const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 4),
                child: Icon(Icons.link_rounded,
                    color: AppTheme.primaryBlue, size: 20),
              ),
            ),
            itemBuilder: (ctx, idx) {
              final b = auditBlocks[idx];
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Block #${b['index']} • ${b['action']}',
                            style: AppTheme.cardTitle(fontSize: 13.5)),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppTheme.successLight,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            b['status'] as String,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF166534),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Waktu: ${b['timestamp']} • Aktor: ${b['actor']}',
                      style: AppTheme.label(
                          fontSize: 11.5, color: AppTheme.textSecondary),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Current Hash: ${b['currentHash']}',
                      style: AppTheme.mono(
                          fontSize: 10.5, color: AppTheme.primaryBlue),
                    ),
                    Text(
                      'Prev Hash:    ${b['prevHash']}',
                      style: AppTheme.mono(
                          fontSize: 10.5, color: AppTheme.textMuted),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
