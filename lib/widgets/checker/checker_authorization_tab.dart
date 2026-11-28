import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../roster_digital_widget.dart';
import 'checker_qr_input_box.dart';
import 'checker_release_card.dart';
import 'checker_active_card.dart';

class CheckerAuthorizationTab extends StatelessWidget {
  final List<Map<String, dynamic>> pendingRelease;
  final TextEditingController tokenInputController;
  final bool showRoster;
  final bool isMobile;
  final VoidCallback onToggleRoster;
  final VoidCallback onVerifyTokenManually;
  final Function(int index) onReleaseKey;

  const CheckerAuthorizationTab({
    super.key,
    required this.pendingRelease,
    required this.tokenInputController,
    required this.showRoster,
    required this.isMobile,
    required this.onToggleRoster,
    required this.onVerifyTokenManually,
    required this.onReleaseKey,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CheckerQrInputBox(
          controller: tokenInputController,
          isMobile: isMobile,
          onVerify: onVerifyTokenManually,
        ),
        const SizedBox(height: 26),
        if (isMobile)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Antrean Otorisasi Penyerahan Kunci Fisik',
                style: AppTheme.sectionTitle(fontSize: 18),
              ),
              Text(
                'Berkas telah lolos verifikasi Petugas Loket (Maker). Siap serahkan fisik kunci.',
                style: AppTheme.body(fontSize: 13),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: onToggleRoster,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: showRoster
                            ? AppTheme.surfaceMuted
                            : AppTheme.primaryBlue,
                        foregroundColor:
                            showRoster ? AppTheme.textPrimary : Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 11),
                      ),
                      icon: Icon(
                        showRoster
                            ? Icons.close_rounded
                            : Icons.calendar_month_rounded,
                        size: 16,
                      ),
                      label: Text(
                        showRoster
                            ? 'Tutup Roster'
                            : 'Cek Roster PBM & Okupansi',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 12.5,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFBFDBFE)),
                    ),
                    child: Text(
                      '${pendingRelease.length} Menunggu',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primaryBlue,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          )
        else
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Antrean Otorisasi Penyerahan Kunci Fisik',
                    style: AppTheme.sectionTitle(fontSize: 18),
                  ),
                  Text(
                    'Berkas telah lolos verifikasi Petugas Loket (Maker). Siap serahkan fisik kunci.',
                    style: AppTheme.body(fontSize: 13),
                  ),
                ],
              ),
              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: onToggleRoster,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: showRoster
                          ? AppTheme.surfaceMuted
                          : AppTheme.primaryBlue,
                      foregroundColor:
                          showRoster ? AppTheme.textPrimary : Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 11),
                    ),
                    icon: Icon(
                      showRoster
                          ? Icons.close_rounded
                          : Icons.calendar_month_rounded,
                      size: 16,
                    ),
                    label: Text(
                      showRoster
                          ? 'Tutup Roster'
                          : 'Cek Roster PBM & Okupansi',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 12.5,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 9),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFBFDBFE)),
                    ),
                    child: Text(
                      '${pendingRelease.length} Kunci Menunggu',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primaryBlue,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),

        if (showRoster) ...[
          const SizedBox(height: 18),
          RosterDigitalWidget(
            onBorrowKey: (item) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                      'Kunci ruangan ${item.room} dipantau pada pos Checker.'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            userProdi: null,
            lockUserProdi: false,
          ),
          const SizedBox(height: 18),
        ],
        const SizedBox(height: 16),
        if (pendingRelease.isEmpty)
          const CheckerEmptyReleaseState()
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: pendingRelease.length,
            separatorBuilder: (ctx, idx) => const SizedBox(height: 14),
            itemBuilder: (ctx, idx) => CheckerReleaseCard(
              loan: pendingRelease[idx],
              index: idx,
              isMobile: isMobile,
              onRelease: onReleaseKey,
            ),
          ),
      ],
    );
  }
}
