import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../roster_digital_widget.dart';
import 'maker_loan_card.dart';
import 'maker_user_card.dart';

class MakerLoanRequestsTab extends StatelessWidget {
  final List<Map<String, dynamic>> incomingRequests;
  final bool isLoadingLoans;
  final bool showRoster;
  final bool isMobile;
  final VoidCallback onToggleRoster;
  final Function(int index) onApprove;
  final Function(int index) onReject;

  const MakerLoanRequestsTab({
    super.key,
    required this.incomingRequests,
    required this.isLoadingLoans,
    required this.showRoster,
    required this.isMobile,
    required this.onToggleRoster,
    required this.onApprove,
    required this.onReject,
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
                  'Antrean Pengajuan di Meja Loket (Pending Maker)',
                  style: AppTheme.sectionTitle(fontSize: 18),
                ),
                Text(
                  'Periksa kelayakan KTM/NIP, surat pengantar, dan ketiadaan bentrok jadwal.',
                  style: AppTheme.body(fontSize: 13),
                ),
              ],
            ),
            ElevatedButton.icon(
              onPressed: onToggleRoster,
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    showRoster ? AppTheme.surfaceMuted : AppTheme.primaryBlue,
                foregroundColor:
                    showRoster ? AppTheme.textPrimary : Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              ),
              icon: Icon(
                showRoster ? Icons.close_rounded : Icons.calendar_month_rounded,
                size: 16,
              ),
              label: Text(
                showRoster ? 'Tutup Roster' : 'Cek Roster PBM',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 12.5,
                ),
              ),
            ),
          ],
        ),

        if (showRoster) ...[
          const SizedBox(height: 18),
          RosterDigitalWidget(
            onBorrowKey: (item) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  backgroundColor: AppTheme.primaryBlue,
                  content: Text('Pemeriksaan ruangan ${item.room}'),
                ),
              );
            },
            userProdi: null,
            lockUserProdi: false,
          ),
        ],

        const SizedBox(height: 18),

        if (isLoadingLoans)
          const Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 32),
              child: CircularProgressIndicator(),
            ),
          )
        else if (incomingRequests.isEmpty)
          const MakerEmptyLoanState()
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: incomingRequests.length,
            separatorBuilder: (ctx, idx) => const SizedBox(height: 14),
            itemBuilder: (ctx, idx) => MakerLoanCard(
              req: incomingRequests[idx],
              index: idx,
              isMobile: isMobile,
              onApprove: onApprove,
              onReject: onReject,
            ),
          ),
      ],
    );
  }
}
