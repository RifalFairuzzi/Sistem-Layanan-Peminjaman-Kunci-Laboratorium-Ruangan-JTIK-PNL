import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/roster_item.dart';
import '../data/roster_data.dart';
import '../services/roster_status_helper.dart';

class RosterDigitalWidget extends StatefulWidget {
  final Function(RosterScheduleItem item) onBorrowKey;
  /// Prodi pengguna yang sedang login (opsional). Jika diisi, roster akan
  /// otomatis difilter ke prodi yang sesuai saat pertama kali dibuka.
  final String? userProdi;
  /// Jika true, dropdown Prodi dikunci ke prodi pengguna (tidak bisa diubah).
  final bool lockUserProdi;

  const RosterDigitalWidget({
    super.key,
    required this.onBorrowKey,
    this.userProdi,
    this.lockUserProdi = false,
  });

  @override
  State<RosterDigitalWidget> createState() => _RosterDigitalWidgetState();
}

class _RosterDigitalWidgetState extends State<RosterDigitalWidget> {
  String _selectedDay = 'Semua';
  String _selectedProdi = 'Semua Prodi';
  String _selectedClass = 'Semua Kelas';
  String _selectedRoom = 'Semua Ruangan';
  bool _onlyActiveNow = false;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Auto-filter prodi berdasarkan prodi pengguna yang login
    if (widget.userProdi != null && widget.userProdi!.isNotEmpty) {
      final p = widget.userProdi!;
      if (p.contains('TRKJ') || p.contains('Komputer Jaringan')) {
        _selectedProdi = 'Teknologi Rekayasa Komputer Jaringan (TRKJ)';
      } else if (p.contains('TRM') || p.contains('Multimedia')) {
        _selectedProdi = 'Teknologi Rekayasa Multimedia (TRMM)';
      } else if (p.contains('TRPL') || p.contains('Perangkat Lunak')) {
        _selectedProdi = 'Teknologi Rekayasa Perangkat Lunak (TRPL)';
      } else if (p.contains('Informatika') || p.contains(' TI') || p == 'TI') {
        _selectedProdi = 'Teknik Informatika (TI)';
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<RosterScheduleItem> get _filteredSchedules {
    return RosterData.scheduleItems.where((item) {
      final matchesDay = _selectedDay == 'Semua' || item.day == _selectedDay;
      final matchesProdi = _selectedProdi == 'Semua Prodi' || item.prodi == _selectedProdi;
      final matchesClass = _selectedClass == 'Semua Kelas' || item.className == _selectedClass;
      final matchesRoom = _selectedRoom == 'Semua Ruangan' || item.room == _selectedRoom;
      final matchesLiveActive = !_onlyActiveNow || RosterStatusHelper.isClassActiveNow(item);

      final q = _searchQuery.toLowerCase();
      final matchesSearch = q.isEmpty ||
          item.subject.toLowerCase().contains(q) ||
          item.lecturer.toLowerCase().contains(q) ||
          item.room.toLowerCase().contains(q) ||
          item.className.toLowerCase().contains(q);

      return matchesDay && matchesProdi && matchesClass && matchesRoom && matchesLiveActive && matchesSearch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 800;
    final results = _filteredSchedules;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 20 : 32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: AppTheme.borderLight, width: 1.2),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Section dengan Live Clock & Realtime Occupancy
          _buildHeader(isMobile),

          const SizedBox(height: 18),

          // Realtime Status Summary Bar
          _buildRealtimeStatusBar(isMobile),

          const SizedBox(height: 18),
          const Divider(height: 1, color: AppTheme.borderLight),
          const SizedBox(height: 18),

          // Day Filter Tabs (Chips)
          _buildDayTabs(),

          const SizedBox(height: 16),

          // Search and Dropdown Filter Row
          _buildFilterControls(isMobile),

          const SizedBox(height: 20),

          // Results Count Indicator & Reset
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(
                    'Ditemukan ${results.length} Jadwal PBM Terjadwal',
                    style: AppTheme.label(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  if (_onlyActiveNow) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF2F2),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: const Color(0xFFFCA5A5)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(Icons.bolt_rounded, size: 12, color: Color(0xFFDC2626)),
                          SizedBox(width: 4),
                          Text('Filter: Aktif Sekarang', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Color(0xFFDC2626))),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
              if (_searchQuery.isNotEmpty ||
                  _selectedDay != 'Semua' ||
                  (!widget.lockUserProdi && _selectedProdi != 'Semua Prodi') ||
                  _selectedClass != 'Semua Kelas' ||
                  _selectedRoom != 'Semua Ruangan' ||
                  _onlyActiveNow)
                TextButton.icon(
                  onPressed: () {
                    setState(() {
                      _selectedDay = 'Semua';
                      // Jika prodi dikunci, kembalikan ke prodi awal pengguna
                      if (widget.lockUserProdi && widget.userProdi != null) {
                        final p = widget.userProdi!;
                        if (p.contains('TRKJ') || p.contains('Komputer Jaringan')) {
                          _selectedProdi = 'Teknologi Rekayasa Komputer Jaringan (TRKJ)';
                        } else if (p.contains('TRM') || p.contains('Multimedia')) {
                          _selectedProdi = 'Teknologi Rekayasa Multimedia (TRMM)';
                        } else if (p.contains('TRPL') || p.contains('Perangkat Lunak')) {
                          _selectedProdi = 'Teknologi Rekayasa Perangkat Lunak (TRPL)';
                        } else if (p.contains('Informatika') || p.contains(' TI') || p == 'TI') {
                          _selectedProdi = 'Teknik Informatika (TI)';
                        } else {
                          _selectedProdi = 'Semua Prodi';
                        }
                      } else {
                        _selectedProdi = 'Semua Prodi';
                      }
                      _selectedClass = 'Semua Kelas';
                      _selectedRoom = 'Semua Ruangan';
                      _onlyActiveNow = false;
                      _searchQuery = '';
                      _searchController.clear();
                    });
                  },
                  icon: const Icon(Icons.refresh_rounded, size: 16),
                  label: const Text('Reset Filter', style: TextStyle(fontSize: 12)),
                  style: TextButton.styleFrom(
                    foregroundColor: AppTheme.primaryBlue,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  ),
                ),
            ],
          ),

          const SizedBox(height: 16),

          // Schedule Cards Grid / List
          results.isEmpty
              ? _buildEmptyState()
              : GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: isMobile ? 1 : 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: isMobile ? 1.55 : 1.65,
                  ),
                  itemCount: results.length,
                  itemBuilder: (context, index) {
                    return _buildScheduleCard(results[index]);
                  },
                ),
        ],
      ),
    );
  }

  Widget _buildHeader(bool isMobile) {
    final now = DateTime.now().toLocal();
    final today = RosterStatusHelper.getTodayIndoDay(now);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.calendar_month_rounded,
                      color: AppTheme.primaryBlue,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Roster Digital PBM Semester Gasal 2026/2027',
                    style: AppTheme.sectionTitle(fontSize: isMobile ? 17 : 20),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Jadwal 4 Prodi JTIK PNL • Realtime Lab Occupancy Engine (Hari: $today)',
                style: AppTheme.body(fontSize: 13),
              ),
            ],
          ),
        ),
        // Live Badge Indicator
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFFECFDF5),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFA7F3D0)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: const BoxDecoration(
                  color: AppTheme.success,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 7),
              const Text(
                'LIVE REALTIME SYNC',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF065F46),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRealtimeStatusBar(bool isMobile) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const Icon(Icons.sensors_rounded, size: 18, color: AppTheme.primaryBlue),
              const SizedBox(width: 8),
              Text(
                'Status Okupansi Ruang Saat Ini:',
                style: AppTheme.label(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.textPrimary),
              ),
              const SizedBox(width: 12),
              _buildStatusPill('Tersedia', const Color(0xFF059669), const Color(0xFFECFDF5)),
              const SizedBox(width: 6),
              _buildStatusPill('Sedang Kuliah', const Color(0xFFDC2626), const Color(0xFFFEF2F2)),
              const SizedBox(width: 6),
              _buildStatusPill('Segera Dimulai', const Color(0xFF0284C7), const Color(0xFFF0F9FF)),
            ],
          ),
          // Toggle "Hanya Tampilkan yang Berlangsung Sekarang"
          InkWell(
            onTap: () => setState(() => _onlyActiveNow = !_onlyActiveNow),
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: _onlyActiveNow ? const Color(0xFFDC2626) : Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: _onlyActiveNow ? const Color(0xFFDC2626) : AppTheme.borderLight),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.bolt_rounded,
                    size: 15,
                    color: _onlyActiveNow ? Colors.white : const Color(0xFFDC2626),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    _onlyActiveNow ? 'Mode: Aktif Sekarang' : 'Filter: Aktif Sekarang',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: _onlyActiveNow ? Colors.white : AppTheme.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusPill(String title, Color color, Color bg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 5, height: 5, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 4),
          Text(title, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: color)),
        ],
      ),
    );
  }

  Widget _buildDayTabs() {
    final days = ['Semua', ...RosterData.days];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: days.map((day) {
          final isSelected = _selectedDay == day;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(
                day,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected ? Colors.white : AppTheme.textSecondary,
                ),
              ),
              selected: isSelected,
              selectedColor: AppTheme.primaryBlue,
              backgroundColor: AppTheme.surfaceMuted,
              showCheckmark: false,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(
                  color: isSelected ? AppTheme.primaryBlue : AppTheme.borderLight,
                ),
              ),
              onSelected: (_) => setState(() => _selectedDay = day),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildFilterControls(bool isMobile) {
    return isMobile
        ? Column(
            children: [
              _buildSearchField(),
              const SizedBox(height: 10),
              if (!widget.lockUserProdi) ...[
                _buildDropdownProdi(),
                const SizedBox(height: 10),
              ],
              _buildDropdownClass(),
              const SizedBox(height: 10),
              _buildDropdownRoom(),
            ],
          )
        : Row(
            children: [
              Expanded(flex: 3, child: _buildSearchField()),
              if (!widget.lockUserProdi) ...[
                const SizedBox(width: 12),
                Expanded(flex: 2, child: _buildDropdownProdi()),
              ],
              const SizedBox(width: 12),
              Expanded(flex: 2, child: _buildDropdownClass()),
              const SizedBox(width: 12),
              Expanded(flex: 2, child: _buildDropdownRoom()),
            ],
          );
  }

  Widget _buildDropdownProdi() {
    return DropdownButtonFormField<String>(
      initialValue: _selectedProdi,
      decoration: InputDecoration(
        filled: true,
        fillColor: AppTheme.surfaceMuted,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppTheme.borderLight),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppTheme.borderLight),
        ),
      ),
      items: RosterData.prodiList.map((p) {
        return DropdownMenuItem(
          value: p,
          child: Text(p, style: const TextStyle(fontSize: 12.5)),
        );
      }).toList(),
      onChanged: (val) {
        if (val != null) {
          setState(() {
            _selectedProdi = val;
            _selectedClass = 'Semua Kelas';
          });
        }
      },
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      onChanged: (val) => setState(() => _searchQuery = val.trim()),
      decoration: InputDecoration(
        hintText: 'Cari mata kuliah, dosen, ruangan, atau kelas...',
        hintStyle: const TextStyle(fontSize: 12.5, color: AppTheme.textMuted),
        prefixIcon: const Icon(Icons.search_rounded, size: 20, color: AppTheme.textSecondary),
        suffixIcon: _searchQuery.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.clear_rounded, size: 18),
                onPressed: () => setState(() {
                  _searchController.clear();
                  _searchQuery = '';
                }),
              )
            : null,
        filled: true,
        fillColor: AppTheme.surfaceMuted,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppTheme.borderLight),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppTheme.borderLight),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppTheme.primaryBlue, width: 1.5),
        ),
      ),
    );
  }

  Widget _buildDropdownClass() {
    final availableClasses = RosterData.getClassesForProdi(_selectedProdi);
    final effectiveClass = availableClasses.contains(_selectedClass) ? _selectedClass : availableClasses.first;

    return DropdownButtonFormField<String>(
      key: ValueKey('dropdown_class_${_selectedProdi}_$effectiveClass'),
      initialValue: effectiveClass,
      decoration: InputDecoration(
        filled: true,
        fillColor: AppTheme.surfaceMuted,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppTheme.borderLight),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppTheme.borderLight),
        ),
      ),
      items: availableClasses.map((cls) {
        return DropdownMenuItem(
          value: cls,
          child: Text(cls, style: const TextStyle(fontSize: 12.5)),
        );
      }).toList(),
      onChanged: (val) {
        if (val != null) setState(() => _selectedClass = val);
      },
    );
  }

  Widget _buildDropdownRoom() {
    return DropdownButtonFormField<String>(
      initialValue: _selectedRoom,
      decoration: InputDecoration(
        filled: true,
        fillColor: AppTheme.surfaceMuted,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppTheme.borderLight),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppTheme.borderLight),
        ),
      ),
      items: RosterData.rooms.map((rm) {
        return DropdownMenuItem(
          value: rm,
          child: Text(rm, style: const TextStyle(fontSize: 12.5)),
        );
      }).toList(),
      onChanged: (val) {
        if (val != null) setState(() => _selectedRoom = val);
      },
    );
  }

  Widget _buildScheduleCard(RosterScheduleItem item) {
    final bool isLab = item.room.startsWith('TIK.1') ||
        item.room.startsWith('TIK.2') ||
        item.room.startsWith('TDC');
    final liveStatus = RosterStatusHelper.evaluateLiveStatus(item);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: liveStatus.status == RoomLiveStatus.inClass
              ? const Color(0xFFFCA5A5)
              : (isLab ? const Color(0xFFBFDBFE) : AppTheme.borderLight),
          width: 1.2,
        ),
        boxShadow: AppTheme.softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Row 1: Badges (Day, Class, Live Status)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryBlue,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      item.day,
                      style: AppTheme.label(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFDBEAFE)),
                    ),
                    child: Text(
                      item.className,
                      style: AppTheme.label(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primaryBlue,
                      ),
                    ),
                  ),
                ],
              ),
              // Live Status Badge Realtime
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: liveStatus.bgColor,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: liveStatus.borderColor),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(liveStatus.icon, size: 12, color: liveStatus.color),
                    const SizedBox(width: 4),
                    Text(
                      liveStatus.label,
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                        color: liveStatus.color,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 6),

          // Detail Status Text (Sisa waktu atau keterangan)
          Text(
            liveStatus.detailText,
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: liveStatus.color),
          ),

          const SizedBox(height: 4),

          // Subject Name
          Text(
            item.subject,
            style: AppTheme.cardTitle(fontSize: 14.5),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),

          const SizedBox(height: 4),

          // Lecturer Name
          Row(
            children: [
              const Icon(Icons.person_outline_rounded, size: 14, color: AppTheme.textSecondary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  item.lecturer,
                  style: AppTheme.body(fontSize: 12),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),

          const SizedBox(height: 6),
          const Divider(height: 1, color: AppTheme.borderLight),
          const SizedBox(height: 6),

          // Bottom Bar: Time Range & Quick Action Pinjam Ruangan
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.access_time_rounded, size: 13, color: AppTheme.textMuted),
                  const SizedBox(width: 5),
                  Text(
                    item.timeRange,
                    style: AppTheme.label(fontSize: 11, color: AppTheme.textSecondary),
                  ),
                ],
              ),
              InkWell(
                onTap: () => widget.onBorrowKey(item),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: liveStatus.status == RoomLiveStatus.inClass
                        ? const Color(0xFFFEF2F2)
                        : const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: liveStatus.status == RoomLiveStatus.inClass
                          ? const Color(0xFFFCA5A5)
                          : const Color(0xFFBFDBFE),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.vpn_key_rounded,
                        size: 13,
                        color: liveStatus.status == RoomLiveStatus.inClass
                            ? const Color(0xFFDC2626)
                            : AppTheme.primaryBlue,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        liveStatus.status == RoomLiveStatus.inClass
                            ? 'Lab Dipakai (${item.room})'
                            : 'Pinjam (${item.room})',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: liveStatus.status == RoomLiveStatus.inClass
                              ? const Color(0xFFDC2626)
                              : AppTheme.primaryBlue,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          Icon(Icons.event_busy_rounded, size: 48, color: AppTheme.textMuted.withValues(alpha: 0.5)),
          const SizedBox(height: 12),
          Text(
            'Tidak Ada Jadwal yang Cocok',
            style: AppTheme.cardTitle(color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 6),
          Text(
            'Silakan ubah pilihan hari, kelas, atau kata kunci pencarian Anda.',
            style: AppTheme.body(fontSize: 13),
          ),
        ],
      ),
    );
  }
}
