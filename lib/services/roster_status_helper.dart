import 'package:flutter/material.dart';
import '../models/roster_item.dart';
import '../data/roster_data.dart';

enum RoomLiveStatus {
  available, // 🟢 Ruang Kosong / Bebas Jadwal
  inClass, // 🔴 Sedang Kuliah PBM Reguler
  loaned, // 🟡 Sedang Dipinjam Mahasiswa / Dosen
  upcoming, // 🔵 Kuliah Segera Dimulai (< 30 menit)
}

class RosterStatusInfo {
  final RoomLiveStatus status;
  final String label;
  final String detailText;
  final Color color;
  final Color bgColor;
  final Color borderColor;
  final IconData icon;

  const RosterStatusInfo({
    required this.status,
    required this.label,
    required this.detailText,
    required this.color,
    required this.bgColor,
    required this.borderColor,
    required this.icon,
  });
}

class RosterStatusHelper {
  static const List<String> _indoDays = [
    '',
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];

  static String getTodayIndoDay([DateTime? target]) {
    final dt = target ?? DateTime.now().toLocal();
    final idx = dt.weekday;
    if (idx >= 1 && idx <= 7) return _indoDays[idx];
    return 'Senin';
  }

  /// Mengevaluasi status realtime untuk sebuah jadwal perkuliahan
  static RosterStatusInfo evaluateLiveStatus(
    RosterScheduleItem item, {
    List<String>? activeLoanedRooms,
    DateTime? mockTime,
  }) {
    final now = mockTime ?? DateTime.now().toLocal();
    final todayDay = getTodayIndoDay(now);
    final currentMinutes = now.hour * 60 + now.minute;

    final parsedTime = _parseTimeRange(item.timeRange);
    final startMinutes = parsedTime['start'] ?? 0;
    final endMinutes = parsedTime['end'] ?? 0;

    final isSameDay = item.day.toLowerCase() == todayDay.toLowerCase();
    final isLoaned = activeLoanedRooms?.contains(item.room) ?? false;

    // 1. Jika ruangan sedang aktif dipinjam di Supabase
    if (isLoaned) {
      return const RosterStatusInfo(
        status: RoomLiveStatus.loaned,
        label: 'SEDANG DIPINJAM',
        detailText: 'Kunci aktif digunakan mahasiswa/dosen',
        color: Color(0xFFD97706),
        bgColor: Color(0xFFFFFBEB),
        borderColor: Color(0xFFFDE68A),
        icon: Icons.vpn_key_rounded,
      );
    }

    // 2. Jika hari ini sama dengan hari jadwal
    if (isSameDay) {
      // a. Sedang berlangsung jam kuliah
      if (currentMinutes >= startMinutes && currentMinutes <= endMinutes) {
        final remaining = endMinutes - currentMinutes;
        return RosterStatusInfo(
          status: RoomLiveStatus.inClass,
          label: 'SEDANG KULIAH PBM',
          detailText: remaining > 0 ? 'Sisa $remaining menit (s/d ${_formatMinutes(endMinutes)})' : 'Segera berakhir',
          color: const Color(0xFFDC2626),
          bgColor: const Color(0xFFFEF2F2),
          borderColor: const Color(0xFFFCA5A5),
          icon: Icons.menu_book_rounded,
        );
      }

      // b. Kuliah akan dimulai dalam < 30 menit
      if (currentMinutes < startMinutes && (startMinutes - currentMinutes) <= 30) {
        final waitMin = startMinutes - currentMinutes;
        return RosterStatusInfo(
          status: RoomLiveStatus.upcoming,
          label: 'SEGERA DIMULAI',
          detailText: 'Mulai $waitMin menit lagi (${_formatMinutes(startMinutes)})',
          color: const Color(0xFF0284C7),
          bgColor: const Color(0xFFF0F9FF),
          borderColor: const Color(0xFFBAE6FD),
          icon: Icons.alarm_rounded,
        );
      }
    }

    // 3. Default: Ruangan Tersedia / Bebas Jadwal
    return const RosterStatusInfo(
      status: RoomLiveStatus.available,
      label: 'RUANGAN TERSEDIA',
      detailText: 'Bebas jadwal PBM, siap dipinjam',
      color: Color(0xFF059669),
      bgColor: Color(0xFFECFDF5),
      borderColor: Color(0xFFA7F3D0),
      icon: Icons.check_circle_outline_rounded,
    );
  }

  /// Mengecek apakah item jadwal sedang aktif hari ini (in-class atau upcoming)
  static bool isClassActiveNow(RosterScheduleItem item, {DateTime? mockTime}) {
    final now = mockTime ?? DateTime.now().toLocal();
    final todayDay = getTodayIndoDay(now);
    if (item.day.toLowerCase() != todayDay.toLowerCase()) return false;

    final currentMinutes = now.hour * 60 + now.minute;
    final parsedTime = _parseTimeRange(item.timeRange);
    final startMinutes = parsedTime['start'] ?? 0;
    final endMinutes = parsedTime['end'] ?? 0;

    return currentMinutes >= (startMinutes - 15) && currentMinutes <= endMinutes;
  }

  static Map<String, int> _parseTimeRange(String rangeStr) {
    try {
      // Contoh: "07:30 - 10:00 (Sesi 1-3)" atau "13:30 - 17:10"
      final clean = rangeStr.split('(').first.trim();
      final parts = clean.split('-');
      if (parts.length == 2) {
        final startParts = parts[0].trim().split(':');
        final endParts = parts[1].trim().split(':');

        final startMin = int.parse(startParts[0]) * 60 + int.parse(startParts[1]);
        final endMin = int.parse(endParts[0]) * 60 + int.parse(endParts[1]);
        return {'start': startMin, 'end': endMin};
      }
    } catch (_) {}
    return {'start': 450, 'end': 600}; // Default fallback
  }

  static String _formatMinutes(int totalMinutes) {
    final h = (totalMinutes ~/ 60).toString().padLeft(2, '0');
    final m = (totalMinutes % 60).toString().padLeft(2, '0');
    return '$h:$m WIB';
  }

  /// Menghitung ringkasan realtime okupansi seluruh 40+ ruangan di JTIK PNL
  static Map<String, int> getLiveRoomsOccupancySummary({
    List<String>? activeLoanedRooms,
    DateTime? mockTime,
  }) {
    final now = mockTime ?? DateTime.now().toLocal();
    final todayDay = getTodayIndoDay(now);
    final currentMinutes = now.hour * 60 + now.minute;

    final allRealRooms = RosterData.rooms.where((r) => r != 'Semua Ruangan').toList();
    final totalRooms = allRealRooms.length; // 41 rooms

    final occupiedRooms = <String>{};
    final upcomingRooms = <String>{};

    for (final item in RosterData.scheduleItems) {
      if (item.day.toLowerCase() != todayDay.toLowerCase()) continue;

      final parsed = _parseTimeRange(item.timeRange);
      final startMin = parsed['start'] ?? 0;
      final endMin = parsed['end'] ?? 0;

      if (currentMinutes >= startMin && currentMinutes <= endMin) {
        occupiedRooms.add(item.room);
      } else if (currentMinutes < startMin && (startMin - currentMinutes) <= 30) {
        upcomingRooms.add(item.room);
      }
    }

    final loanedCount = activeLoanedRooms?.length ?? 0;
    final inClassCount = occupiedRooms.length;
    final upcomingCount = upcomingRooms.difference(occupiedRooms).length;
    final availableCount = (totalRooms - inClassCount - loanedCount).clamp(0, totalRooms);

    return {
      'total': totalRooms,
      'available': availableCount,
      'inClass': inClassCount,
      'upcoming': upcomingCount,
      'loaned': loanedCount,
    };
  }
}
