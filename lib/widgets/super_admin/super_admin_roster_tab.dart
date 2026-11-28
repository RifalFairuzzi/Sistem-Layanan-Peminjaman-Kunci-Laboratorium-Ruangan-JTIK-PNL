import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../roster_digital_widget.dart';

class SuperAdminRosterTab extends StatelessWidget {
  final bool isMobile;

  const SuperAdminRosterTab({super.key, required this.isMobile});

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
                  'Supervisi Roster Digital PBM Gasal 2026/2027',
                  style: AppTheme.sectionTitle(fontSize: 17),
                ),
                Text(
                  'Pemantauan jadwal perkuliahan 4 Program Studi (TRKJ, TRM, TRPL, TI) terhubung kunci lab.',
                  style: AppTheme.body(fontSize: 12.5),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 18),
        RosterDigitalWidget(
          onBorrowKey: (item) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                backgroundColor: AppTheme.primaryBlue,
                content: Text(
                  'Kajur Command: Membuka data penggunaan kunci ruangan ${item.room}.',
                ),
              ),
            );
          },
          userProdi: null,
          lockUserProdi: false,
        ),
      ],
    );
  }
}
