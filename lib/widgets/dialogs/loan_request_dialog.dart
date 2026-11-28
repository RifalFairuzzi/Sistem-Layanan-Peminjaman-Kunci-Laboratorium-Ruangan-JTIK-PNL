import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../models/roster_item.dart';
import '../../data/roster_data.dart';
import '../../services/supabase_service.dart';

class LoanRequestDialog {
  /// Membuka dialog peminjaman kunci.
  /// Jika [rosterItem] diberikan: Mode Peminjaman Sesuai Jadwal Roster PBM (100% Otomatis).
  /// Jika [rosterItem] bernilai null: Mode Peminjaman Mandiri / Custom (di luar jadwal).
  static Future<void> show({
    required BuildContext context,
    RosterScheduleItem? rosterItem,
    required VoidCallback onLoanSubmitted,
  }) {
    return showDialog(
      context: context,
      builder: (ctx) => _LoanRequestDialogContent(
        rosterItem: rosterItem,
        onLoanSubmitted: onLoanSubmitted,
      ),
    );
  }
}

class _LoanRequestDialogContent extends StatefulWidget {
  final RosterScheduleItem? rosterItem;
  final VoidCallback onLoanSubmitted;

  const _LoanRequestDialogContent({
    this.rosterItem,
    required this.onLoanSubmitted,
  });

  @override
  State<_LoanRequestDialogContent> createState() => _LoanRequestDialogContentState();
}

class _LoanRequestDialogContentState extends State<_LoanRequestDialogContent> {
  final SupabaseService _supabaseService = SupabaseService();
  late final TextEditingController _purposeController;
  late final List<String> _labOptions;
  late String _selectedRoom;
  late TimeOfDay _returnTime;
  bool _isSubmitting = false;

  bool get _isFromRoster => widget.rosterItem != null;

  @override
  void initState() {
    super.initState();

    // 1. Bangun daftar master 41 ruangan resmi
    _labOptions = RosterData.roomFullNames.entries
        .map((e) => '${e.key} - ${e.value}')
        .toList();

    // 2. Ruangan terpilih
    if (_isFromRoster) {
      final code = widget.rosterItem!.room.trim();
      final matched = _labOptions.firstWhere(
        (opt) => opt.startsWith('$code -') || opt == code,
        orElse: () {
          final custom = '$code - Ruang Laboratorium/Kelas JTIK';
          _labOptions.insert(0, custom);
          return custom;
        },
      );
      _selectedRoom = matched;
    } else {
      _selectedRoom = _labOptions.first;
    }

    // 3. Keperluan Penggunaan (Otomatis jika dari Roster)
    if (_isFromRoster) {
      final item = widget.rosterItem!;
      _purposeController = TextEditingController(
        text: 'Perkuliahan PBM: ${item.subject} (Kelas ${item.className} - Dosen: ${item.lecturer})',
      );
    } else {
      _purposeController = TextEditingController();
    }

    // 4. Batas Jam Pengembalian (Otomatis dari akhir sesi jika dari Roster)
    if (_isFromRoster) {
      _returnTime = _getEndTimeForPeriod(widget.rosterItem!.periodEnd);
    } else {
      _returnTime = const TimeOfDay(hour: 17, minute: 0);
    }
  }

  /// Menghitung jam selesai perkuliahan PBM berdasarkan nomor sesi terakhir
  static TimeOfDay _getEndTimeForPeriod(int periodEnd) {
    switch (periodEnd) {
      case 1:
        return const TimeOfDay(hour: 8, minute: 20);
      case 2:
        return const TimeOfDay(hour: 9, minute: 10);
      case 3:
        return const TimeOfDay(hour: 10, minute: 0);
      case 4:
        return const TimeOfDay(hour: 11, minute: 10);
      case 5:
        return const TimeOfDay(hour: 12, minute: 0);
      case 6:
        return const TimeOfDay(hour: 12, minute: 50);
      case 7:
        return const TimeOfDay(hour: 14, minute: 20);
      case 8:
        return const TimeOfDay(hour: 15, minute: 10);
      case 9:
        return const TimeOfDay(hour: 16, minute: 0);
      case 10:
        return const TimeOfDay(hour: 17, minute: 10);
      case 11:
      default:
        return const TimeOfDay(hour: 18, minute: 0);
    }
  }

  @override
  void dispose() {
    _purposeController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (_isSubmitting) return;

    final purpose = _purposeController.text.trim();
    if (purpose.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Mohon isi keperluan penggunaan ruangan.'),
          backgroundColor: AppTheme.danger,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final now = DateTime.now();
      final returnDt = DateTime(
        now.year,
        now.month,
        now.day,
        _returnTime.hour,
        _returnTime.minute,
      );

      final roomCode = _selectedRoom.split(' - ').first.trim();
      final roomName = _selectedRoom.contains(' - ')
          ? _selectedRoom.split(' - ').sublist(1).join(' - ').trim()
          : _selectedRoom;

      await _supabaseService.createLoanRequest(
        roomCode: roomCode,
        roomName: roomName,
        purpose: purpose,
        returnTime: returnDt,
      );

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppTheme.success,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            content: Row(
              children: const [
                Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
                SizedBox(width: 10),
                Text(
                  'Pengajuan Terkirim ke Database Supabase! Menunggu Maker.',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        );
        widget.onLoanSubmitted();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSubmitting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppTheme.danger,
            content: Text('Gagal mengirim pengajuan: $e'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Material(
        color: Colors.transparent,
        child: Container(
          width: 530,
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppTheme.borderLight, width: 1.2),
            boxShadow: AppTheme.islandShadow,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: _isFromRoster ? const Color(0xFFECFDF5) : const Color(0xFFEFF6FF),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            _isFromRoster ? Icons.event_available_rounded : Icons.add_task_rounded,
                            color: _isFromRoster ? const Color(0xFF059669) : AppTheme.primaryBlue,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _isFromRoster ? 'Peminjaman Sesuai Roster PBM' : 'Ajukan Peminjaman Kunci',
                              style: AppTheme.cardTitle(fontSize: 16.5),
                            ),
                            Text(
                              'Verifikasi 2 Petugas (Maker-Checker)',
                              style: AppTheme.label(fontSize: 11.5, color: AppTheme.textSecondary),
                            ),
                          ],
                        ),
                      ],
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded, size: 20, color: AppTheme.textMuted),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Mode Badge Banner
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: _isFromRoster ? const Color(0xFFF0FDF4) : const Color(0xFFF0F9FF),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: _isFromRoster ? const Color(0xFFBBF7D0) : const Color(0xFFBAE6FD),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _isFromRoster ? Icons.verified_rounded : Icons.tune_rounded,
                        size: 16,
                        color: _isFromRoster ? const Color(0xFF16A34A) : const Color(0xFF0284C7),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _isFromRoster
                              ? 'Mode Roster: Data ruangan, keperluan PBM, dan batas jam kembali sinkron otomatis.'
                              : 'Mode Custom: Peminjaman mandiri di luar jam kuliah (tugas akhir / riset bebas).',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: _isFromRoster ? const Color(0xFF166534) : const Color(0xFF0369A1),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),
                const Divider(height: 1, color: AppTheme.borderLight),
                const SizedBox(height: 18),

                // 1. Pilih Ruangan
                Text(
                  'Laboratorium / Ruangan:',
                  style: AppTheme.label(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  initialValue: _selectedRoom,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: _isFromRoster ? const Color(0xFFF8FAFC) : AppTheme.surfaceMuted,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppTheme.borderLight),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppTheme.borderLight),
                    ),
                  ),
                  items: _labOptions.map((room) {
                    return DropdownMenuItem(
                      value: room,
                      child: Text(
                        room,
                        style: const TextStyle(fontSize: 13),
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }).toList(),
                  onChanged: _isFromRoster
                      ? null // Terkunci sesuai jadwal roster agar tidak salah ruangan
                      : (val) {
                          if (val != null) setState(() => _selectedRoom = val);
                        },
                ),

                const SizedBox(height: 14),

                // 2. Keperluan Penggunaan
                Text(
                  'Keperluan Penggunaan:',
                  style: AppTheme.label(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _purposeController,
                  maxLines: 2,
                  readOnly: _isFromRoster, // Terkunci otomatis jika dari roster
                  decoration: InputDecoration(
                    hintText: 'Contoh: Praktikum Mandiri Tugas Akhir & Server',
                    hintStyle: const TextStyle(fontSize: 13, color: AppTheme.textMuted),
                    filled: true,
                    fillColor: _isFromRoster ? const Color(0xFFF8FAFC) : AppTheme.surfaceMuted,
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

                const SizedBox(height: 14),

                // 3. Batas Jam Pengembalian Kunci
                Text(
                  'Batas Jam Pengembalian Kunci:',
                  style: AppTheme.label(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                InkWell(
                  onTap: _isFromRoster
                      ? null // Jam pengembalian otomatis disesuaikan dengan jam selesai sesi kuliah
                      : () async {
                          final picked = await showTimePicker(
                            context: context,
                            initialTime: _returnTime,
                          );
                          if (picked != null) setState(() => _returnTime = picked);
                        },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: _isFromRoster ? const Color(0xFFF8FAFC) : AppTheme.surfaceMuted,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.borderLight),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${_returnTime.format(context)} (${_returnTime.hour.toString().padLeft(2, '0')}:${_returnTime.minute.toString().padLeft(2, '0')} WIB)',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: _isFromRoster ? const Color(0xFF166534) : AppTheme.textPrimary,
                          ),
                        ),
                        Icon(
                          Icons.access_time_rounded,
                          size: 18,
                          color: _isFromRoster ? const Color(0xFF16A34A) : AppTheme.textSecondary,
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // SOP Petugas Maker-Checker
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.borderLight),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.security_rounded, color: AppTheme.primaryBlue, size: 18),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Pengajuan akan diverifikasi oleh Petugas Maker (Loket JTIK) lalu diotorisasi oleh Petugas Checker saat penyerahan kunci fisik.',
                          style: AppTheme.label(fontSize: 11, color: AppTheme.textSecondary),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),

                // Tombol Submit
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _isSubmitting ? null : _handleSubmit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _isFromRoster ? const Color(0xFF16A34A) : AppTheme.primaryBlue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: _isSubmitting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : const Icon(Icons.send_rounded, size: 18),
                    label: Text(
                      _isSubmitting
                          ? 'Mengirim Pengajuan...'
                          : (_isFromRoster ? 'Kirim Pengajuan Sesuai Jadwal' : 'Kirim Pengajuan Peminjaman'),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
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
