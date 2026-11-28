class RosterScheduleItem {
  final String id;
  final String prodi; // TRKJ, TRMM, TRPL, TI
  final String className; // e.g. TRMM 1A, TRKJ 1A, TI 1A
  final String day; // Senin, Selasa, Rabu, Kamis, Jumat
  final String timeRange; // e.g. 07:30 - 10:00
  final String subject; // e.g. Praktik Grafika dan Pengolahan Citra
  final String lecturer; // e.g. Novira Dwina, SST., M.T.
  final String room; // e.g. TIK.204, TDC-308
  final String roomCategory; // Laboratorium Komputer, Ruang Teori, Studio Multimedia
  final int periodStart;
  final int periodEnd;

  const RosterScheduleItem({
    required this.id,
    required this.prodi,
    required this.className,
    required this.day,
    required this.timeRange,
    required this.subject,
    required this.lecturer,
    required this.room,
    required this.roomCategory,
    required this.periodStart,
    required this.periodEnd,
  });
}
