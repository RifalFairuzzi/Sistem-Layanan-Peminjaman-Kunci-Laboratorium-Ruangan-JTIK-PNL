import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import 'maker_user_card.dart';

class MakerUserVerificationTab extends StatelessWidget {
  final List<Map<String, dynamic>> pendingUsers;
  final List<Map<String, dynamic>> verifiedUsersHistory;
  final TextEditingController searchController;
  final String searchQuery;
  final bool isLoadingUsers;
  final bool isMobile;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;
  final VoidCallback onRefresh;
  final Function(int index) onApprove;
  final Function(int index) onReject;

  const MakerUserVerificationTab({
    super.key,
    required this.pendingUsers,
    required this.verifiedUsersHistory,
    required this.searchController,
    required this.searchQuery,
    required this.isLoadingUsers,
    required this.isMobile,
    required this.onSearchChanged,
    required this.onClearSearch,
    required this.onRefresh,
    required this.onApprove,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    final filteredUsers = pendingUsers.where((u) {
      if (searchQuery.isEmpty) return true;
      final q = searchQuery.toLowerCase();
      final name = (u['student_name'] ?? '').toString().toLowerCase();
      final nim = (u['nim'] ?? '').toString().toLowerCase();
      final prodi = (u['prodi'] ?? '').toString().toLowerCase();
      return name.contains(q) || nim.contains(q) || prodi.contains(q);
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Banner Penjelasan Verifikasi Akun
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xFFEFF6FF),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFBFDBFE), width: 1.3),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: const BoxDecoration(
                    color: Colors.white, shape: BoxShape.circle),
                child: const Icon(Icons.shield_outlined,
                    color: AppTheme.primaryBlue, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Gerbang Keamanan Identitas (Two-Tier Gatekeeping)',
                      style: AppTheme.cardTitle(
                          fontSize: 14.5, color: AppTheme.primaryBlue),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Seluruh akun mahasiswa dan dosen yang baru mendaftar wajib diverifikasi secara fisik oleh Petugas Loket (Maker). Sebelum Anda menyetujui akun pemohon, seluruh fitur di dashboard pemohon akan terkunci total.',
                      style: AppTheme.body(fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),

        // Search Bar & Filter
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: searchController,
                onChanged: onSearchChanged,
                decoration: InputDecoration(
                  hintText:
                      'Cari pemohon berdasarkan Nama, NIM, atau Program Studi...',
                  hintStyle: const TextStyle(
                      fontSize: 12.5, color: AppTheme.textMuted),
                  prefixIcon: const Icon(Icons.search_rounded,
                      size: 20, color: AppTheme.textSecondary),
                  suffixIcon: searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded, size: 18),
                          onPressed: onClearSearch,
                        )
                      : null,
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppTheme.borderLight),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppTheme.borderLight),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF3C7),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFFDE68A)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.lock_clock_rounded,
                      size: 18, color: Color(0xFFB45309)),
                  const SizedBox(width: 6),
                  Text(
                    '${pendingUsers.length} Menunggu ACC',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFB45309),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              onPressed: onRefresh,
              icon: const Icon(Icons.refresh_rounded,
                  color: AppTheme.primaryBlue),
              tooltip: 'Segarkan Data Realtime dari Supabase',
            ),
          ],
        ),
        const SizedBox(height: 20),

        // Section A: Antrean Akun Menunggu Persetujuan
        Text(
          'Daftar Pemohon Menunggu Verifikasi KTM / Identitas (${filteredUsers.length})',
          style: AppTheme.sectionTitle(fontSize: 16.5),
        ),
        Text(
          'Cocokkan foto, nama, dan NIM/NIP dengan KTM fisik pemohon yang hadir di loket.',
          style: AppTheme.body(fontSize: 12.5),
        ),
        const SizedBox(height: 14),

        if (isLoadingUsers && pendingUsers.isEmpty)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(28),
              child: CircularProgressIndicator(),
            ),
          )
        else if (filteredUsers.isEmpty)
          const MakerEmptyUsersState()
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: filteredUsers.length,
            separatorBuilder: (ctx, idx) => const SizedBox(height: 12),
            itemBuilder: (ctx, idx) => MakerUserCard(
              user: filteredUsers[idx],
              index: idx,
              isMobile: isMobile,
              onApprove: onApprove,
              onReject: onReject,
            ),
          ),

        const SizedBox(height: 32),

        // Section B: Riwayat Akun yang Telah Diaktifkan
        Text(
          'Riwayat Akun Telah Diaktifkan (${verifiedUsersHistory.length})',
          style: AppTheme.sectionTitle(fontSize: 16.5),
        ),
        Text(
          'Pengguna berikut telah memiliki akses penuh untuk meminjam kunci laboratorium.',
          style: AppTheme.body(fontSize: 12.5),
        ),
        const SizedBox(height: 14),

        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: verifiedUsersHistory.length,
          separatorBuilder: (ctx, idx) => const SizedBox(height: 10),
          itemBuilder: (ctx, idx) => MakerVerifiedUserCard(
            item: verifiedUsersHistory[idx],
            isMobile: isMobile,
          ),
        ),
      ],
    );
  }
}
