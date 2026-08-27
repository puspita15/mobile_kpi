import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:animate_do/animate_do.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/shared_widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:io';
import '../../config/api_config.dart';

// ==================== BOTTOM SHEET MENU ITEMS ====================
class _SheetMenuItem {
  final FaIconData icon;
  final String label;
  final String route;
  const _SheetMenuItem(this.icon, this.label, this.route);
}

// _absensiItems removed as it now routes directly to /presensi

const _projectItems = [
  _SheetMenuItem(FontAwesomeIcons.listCheck, 'Daftar Proyek', '/project-list'),
  _SheetMenuItem(FontAwesomeIcons.tableCells, 'Kanban Saya', '/kanban'),
  _SheetMenuItem(
    FontAwesomeIcons.userCheck,
    'Approval Double Job (TL)',
    '/project-list',
  ),
  _SheetMenuItem(
    FontAwesomeIcons.circlePlus,
    'Buat Proyek (TL)',
    '/create-project',
  ),
  _SheetMenuItem(FontAwesomeIcons.rocket, 'Buat Sprint (TL)', '/create-sprint'),
  _SheetMenuItem(FontAwesomeIcons.squarePlus, 'Buat Task (TL)', '/create-task'),
  _SheetMenuItem(
    FontAwesomeIcons.clipboardCheck,
    'QA / Review Task',
    '/review-submit-task',
  ),
];

const _kpiItems = [
  _SheetMenuItem(FontAwesomeIcons.chartPie, 'Dashboard KPI Saya', '/kpi'),
  _SheetMenuItem(FontAwesomeIcons.star, 'Evaluasi KPI (TL)', '/evaluate-kpi'),
];

// ==================== HOME SCREEN ====================
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedNav = 0;
  String _namaKaryawan = 'Karyawan';
  String _roleKaryawan = 'Karyawan';
  String _posisiKaryawan = 'Staff';
  String _fotoKaryawan = '';

  // Helper untuk font Plus Jakarta Sans khusus Home
  static TextStyle _plusJakartaSans({
    double? fontSize,
    FontWeight? fontWeight,
    Color? color,
    double? height,
    double? letterSpacing,
  }) {
    return GoogleFonts.plusJakartaSans(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _namaKaryawan = prefs.getString('nama_karyawan') ?? 'Karyawan';
      _roleKaryawan = prefs.getString('role') ?? 'Karyawan';
      _posisiKaryawan = prefs.getString('posisi') ?? 'Staff';
      _fotoKaryawan = prefs.getString('foto_karyawan') ?? '';
    });
  }

  final List<Map<String, dynamic>> _weekDays = [
    {'day': 'Sen', 'time': '07:45'},
    {'day': 'Sel', 'time': '07:50'},
    {'day': 'Rab', 'time': '08:15'},
    {'day': 'Kam', 'time': '08:42'},
    {'day': 'Jum', 'time': '09:05'},
  ];

  final List<Map<String, dynamic>> _indicators = [
    {'name': 'Disiplin Kehadiran', 'score': 92, 'weight': '15%'},
    {'name': 'Penyelesaian Proyek', 'score': 88, 'weight': '35%'},
    {'name': 'Ketepatan Deadline', 'score': 78, 'weight': '25%'},
    {'name': 'Kualitas Kerja', 'score': 85, 'weight': '15%'},
    {'name': 'Double Job', 'score': 90, 'weight': '5%'},
    {'name': 'Kerja Sama Tim', 'score': 82, 'weight': '5%'},
  ];

  final List<Map<String, dynamic>> _activeProjects = [
    {
      'name': 'Aplikasi & Web Perhitungan KPI',
      'progress': 0.72,
      'status': 'Berjalan',
    },
    {'name': 'Sprint 14', 'progress': 0.55, 'status': '4 task pending'},
  ];

  Color _getDayColor(String status) {
    switch (status) {
      case 'Excellent':
        return AppColors.success;
      case 'Normal':
        return AppColors.info;
      case 'Butuh Justifikasi':
        return AppColors.primaryDark;
      case 'Danger':
        return AppColors.danger;
      default:
        return Colors.grey;
    }
  }

  String _getAttendanceStatus(String time) {
    final parts = time.split(':');
    final minutes = int.parse(parts[0]) * 60 + int.parse(parts[1]);
    if (minutes < 8 * 60) return 'Excellent';
    if (minutes < 8 * 60 + 30) return 'Normal';
    if (minutes < 9 * 60) return 'Butuh Justifikasi';
    return 'Danger';
  }

  Widget _getAvatarImage() {
    if (_fotoKaryawan.isEmpty) {
      return Image.asset('assets/images/avatar.png', fit: BoxFit.cover);
    }

    if (_fotoKaryawan.startsWith('http')) {
      return Image.network(
        _fotoKaryawan,
        fit: BoxFit.cover,
        errorBuilder: (c, e, s) =>
            Image.asset('assets/images/avatar.png', fit: BoxFit.cover),
      );
    } else if (_fotoKaryawan.startsWith('/uploads')) {
      return Image.network(
        '${ApiConfig.baseUrl}$_fotoKaryawan',
        fit: BoxFit.cover,
        errorBuilder: (c, e, s) =>
            Image.asset('assets/images/avatar.png', fit: BoxFit.cover),
      );
    } else {
      return Image.file(
        File(_fotoKaryawan),
        fit: BoxFit.cover,
        errorBuilder: (c, e, s) =>
            Image.asset('assets/images/avatar.png', fit: BoxFit.cover),
      );
    }
  }

  void _openBottomSheet(String type) {
    List<_SheetMenuItem> items;
    String title;
    switch (type) {
      case 'project':
        items = _projectItems;
        title = 'Menu Project';
        break;
      case 'kpi':
        items = _kpiItems;
        title = 'Menu KPI';
        break;
      default:
        return;
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _BottomSheetContent(title: title, items: items),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: AppDecorations.background,
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _buildHeader(),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
                  children: [
                    FadeInUp(
                      duration: const Duration(milliseconds: 500),
                      child: _buildKpiSummaryWidget(),
                    ),
                    FadeInUp(
                      delay: const Duration(milliseconds: 100),
                      duration: const Duration(milliseconds: 500),
                      child: _buildKpiHighlightWidget(),
                    ),
                    FadeInUp(
                      delay: const Duration(milliseconds: 200),
                      duration: const Duration(milliseconds: 500),
                      child: _buildTodayAttendanceWidget(),
                    ),
                    FadeInUp(
                      delay: const Duration(milliseconds: 300),
                      duration: const Duration(milliseconds: 500),
                      child: _buildActiveProjectsWidget(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildHeader() {
    return Container(
      decoration: BoxDecoration(
        gradient: AppGradients.primary,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(25),
          bottomRight: Radius.circular(25),
        ),
      ),
      padding: EdgeInsets.fromLTRB(
        20,
        MediaQuery.of(context).padding.top + 10,
        20,
        12,
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => _showProfileMenu(),
            child: Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                  ),
                ],
              ),
              padding: const EdgeInsets.all(4),
              child: ClipOval(child: _getAvatarImage()),
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Halo,', style: _plusJakartaSans(
                  fontSize: 13,
                  color: const Color(0xFFFFFDE7),
                  fontWeight: FontWeight.w400,
                )),
                const SizedBox(height: 2),
                Text(
                  _namaKaryawan,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _plusJakartaSans(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  '$_posisiKaryawan | Div. IT',
                  style: _plusJakartaSans(
                    fontSize: 13,
                    color: const Color(0xFFFFFDE7),
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTodayAttendanceWidget() {
    final todayTime = _weekDays.first['time'] as String;
    final todayStatus = _getAttendanceStatus(todayTime);
    final statusColor = _getDayColor(todayStatus);
    return WidgetCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.10),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              Icons.access_time_rounded,
              color: statusColor,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'KEHADIRAN HARI INI',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _plusJakartaSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textGray,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$todayTime WIB',
                  style: _plusJakartaSans(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: statusColor,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.10),
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: Text(
                    todayStatus,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _plusJakartaSans(
                      fontSize: 11,
                      color: statusColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  todayStatus == 'Excellent'
                      ? 'Masuk tepat waktu'
                      : 'Perlu perhatian',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: _plusJakartaSans(
                    fontSize: 11,
                    color: AppColors.textGray,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKpiSummaryWidget() {
    return WidgetCard(
      padding: const EdgeInsets.all(10),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFFFFFCF8),
            border: Border.all(color: const Color(0xFFFFE6D2)),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Stack(
            children: [
              Positioned(
                top: -42,
                right: -38,
                child: Container(
                  width: 128,
                  height: 112,
                  decoration: BoxDecoration(
                    color: AppColors.primaryDark.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(64),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Text(
                          'KPI SAYA',
                          style: _plusJakartaSans(
                            fontSize: 11,
                            color: AppColors.primaryDark,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Center(child: _buildKpiRing()),
                    const SizedBox(height: 14),
                    Center(child: _buildKpiSummaryDetails()),
                    const SizedBox(height: 14),
                    Align(
                      alignment: Alignment.center,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.success.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.arrow_upward_rounded,
                              size: 16,
                              color: AppColors.success,
                            ),
                            const SizedBox(width: 5),
                            Flexible(
                              child: Text(
                                'Naik 3 poin dari periode sebelumnya',
                                style: _plusJakartaSans(
                                  fontSize: 11,
                                  color: AppColors.success,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Align(
                      alignment: Alignment.center,
                      child: TextButton.icon(
                        onPressed: () => Navigator.pushNamed(context, '/kpi'),
                        icon: const Icon(Icons.arrow_forward_rounded, size: 17),
                        label: const Text('Lihat Detail KPI'),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          foregroundColor: AppColors.primaryDark,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildKpiRing() {
    return SizedBox(
      width: 124,
      height: 124,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 124,
            height: 124,
            child: CircularProgressIndicator(
              value: .85,
              strokeWidth: 11,
              backgroundColor: const Color(0xFFFFE8D6),
              valueColor: const AlwaysStoppedAnimation(AppColors.success),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '85',
                style: _plusJakartaSans(
                  fontSize: 34,
                  fontWeight: FontWeight.bold,
                  color: AppColors.success,
                ),
              ),
              Text(
                '/100',
                style: _plusJakartaSans(
                  fontSize: 11,
                  color: AppColors.textGray,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildKpiSummaryDetails() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          'Skor KPI bulan berjalan',
          textAlign: TextAlign.center,
          style: _plusJakartaSans(
            fontSize: 11,
            color: AppColors.textGray,
          ),
        ),
        const SizedBox(height: 7),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: AppColors.success.withOpacity(0.10),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.verified_rounded,
                size: 15,
                color: AppColors.success,
              ),
              const SizedBox(width: 5),
              Text(
                'Sangat Baik',
                style: _plusJakartaSans(
                  fontSize: 11,
                  color: AppColors.success,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 7),
      ],
    );
  }

  Widget _buildKpiHighlightWidget() {
    return WidgetCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'HIGHLIGHT KPI',
            style: _plusJakartaSans(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1,
              color: AppColors.textGray,
            ),
          ),
          const SizedBox(height: 14),
          _buildHighlightItem(Icons.schedule_rounded, _indicators[0]),
          const Divider(height: 1, color: AppColors.border),
          _buildHighlightItem(Icons.task_alt_rounded, _indicators[1]),
          const Divider(height: 1, color: AppColors.border),
          _buildHighlightItem(Icons.event_available_rounded, _indicators[2]),
          const SizedBox(height: 4),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () => Navigator.pushNamed(context, '/kpi'),
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: const Size(0, 32),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                foregroundColor: AppColors.primaryDark,
              ),
              child: const Text('Lihat semua indikator  →'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveProjectsWidget() {
    return WidgetCard(
      padding: const EdgeInsets.all(10),
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFCF8),
          border: Border.all(color: const Color(0xFFFFE6D2)),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'PROJECT AKTIF',
                    style: _plusJakartaSans(
                      fontSize: 11,
                      color: AppColors.primaryDark,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryDark.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Supporting KPI',
                    style: _plusJakartaSans(
                      fontSize: 11,
                      color: AppColors.primaryDark,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ..._activeProjects.asMap().entries.map((entry) {
              final project = entry.value;
              final isPrimary = entry.key == 0;
              final status = project['status'] as String;
              final statusColor = status == 'Berjalan'
                  ? AppColors.success
                  : AppColors.info;
              final projectIcon = isPrimary
                  ? Icons.folder_outlined
                  : Icons.layers_outlined;
              return Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: isPrimary
                              ? AppColors.primaryDark.withOpacity(0.08)
                              : AppColors.info.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: Icon(
                          projectIcon,
                          size: 21,
                          color: isPrimary
                              ? AppColors.primaryDark
                              : AppColors.info,
                        ),
                      ),
                      const SizedBox(width: 11),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              project['name'] as String,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: _plusJakartaSans(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textDark,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(5),
                                    child: LinearProgressIndicator(
                                      value: project['progress'] as double,
                                      minHeight: 8,
                                      backgroundColor: isPrimary
                                          ? const Color(0xFFFFE6D2)
                                          : const Color(0xFFE0ECF7),
                                      valueColor: AlwaysStoppedAnimation(
                                        isPrimary
                                            ? AppColors.primaryDark
                                            : AppColors.info,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '${((project['progress'] as double) * 100).round()}%',
                                  style: _plusJakartaSans(
                                    fontSize: 14,
                                    color: isPrimary
                                        ? AppColors.primaryDark
                                        : AppColors.info,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 7),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: statusColor.withOpacity(0.10),
                                  borderRadius: BorderRadius.circular(7),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.circle,
                                      size: 7,
                                      color: statusColor,
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      status,
                                      style: _plusJakartaSans(
                                        fontSize: 11,
                                        color: statusColor,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (entry.key < _activeProjects.length - 1)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Divider(height: 1, color: AppColors.border),
                    ),
                ],
              );
            }),
            const SizedBox(height: 5),
            Align(
              alignment: Alignment.center,
              child: TextButton.icon(
                onPressed: () => Navigator.pushNamed(context, '/project-list'),
                icon: const Icon(Icons.arrow_forward_rounded, size: 17),
                label: const Text('Lihat Semua Project'),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  foregroundColor: AppColors.primaryDark,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHighlightItem(IconData icon, Map<String, dynamic> indicator) {
    final score = indicator['score'] as int;
    final color = score < 80
        ? AppColors.warning
        : score >= 90
        ? AppColors.success
        : AppColors.info;
    final status = score < 80
        ? 'Perlu Fokus'
        : score >= 90
        ? 'Sangat Baik'
        : 'Baik';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: color.withOpacity(0.10),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              indicator['name'] as String,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: _plusJakartaSans(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textDark,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$score',
                style: _plusJakartaSans(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const SizedBox(height: 3),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  status,
                  style: _plusJakartaSans(
                    fontSize: 11,
                    color: color,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
    final navItems = [
      {'icon': FontAwesomeIcons.house, 'label': 'Beranda', 'type': 'screen'},
      {
        'icon': FontAwesomeIcons.locationDot,
        'label': 'Absensi',
        'type': 'route_presensi',
      },
      {
        'icon': FontAwesomeIcons.handshake,
        'label': 'Project',
        'type': 'sheet_project',
      },
      {'icon': FontAwesomeIcons.chartPie, 'label': 'KPI', 'type': 'sheet_kpi'},
    ];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, -4),
          ),
        ],
        border: const Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: navItems.asMap().entries.map((entry) {
              final i = entry.key;
              final item = entry.value;
              final isActive = _selectedNav == i;
              return GestureDetector(
                onTap: () {
                  setState(() => _selectedNav = i);
                  final type = item['type'] as String;
                  if (type == 'route_presensi')
                    Navigator.pushNamed(context, '/presensi');
                  if (type == 'sheet_project') _openBottomSheet('project');
                  if (type == 'sheet_kpi') _openBottomSheet('kpi');
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isActive
                        ? const Color(0xFFFFF3E0)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FaIcon(
                        item['icon'] as FaIconData,
                        size: 20,
                        color: isActive
                            ? AppColors.primaryDark
                            : AppColors.textGray,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item['label'] as String,
                        style: _plusJakartaSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: isActive
                              ? AppColors.primaryDark
                              : AppColors.textGray,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  void _showProfileMenu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(5),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: const BoxDecoration(shape: BoxShape.circle),
                  child: ClipOval(child: _getAvatarImage()),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _namaKaryawan,
                      style: _plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                    Text(
                      '$_posisiKaryawan - $_roleKaryawan',
                      style: _plusJakartaSans(
                        fontSize: 14,
                        color: AppColors.textGray,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: const FaIcon(
                FontAwesomeIcons.userPen,
                color: AppColors.primaryDark,
              ),
              title: const Text('Edit Profil'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/edit-profile');
              },
            ),
            const Divider(),
            ListTile(
              leading: const FaIcon(
                FontAwesomeIcons.rightFromBracket,
                color: AppColors.danger,
              ),
              title: Text('Logout', style: TextStyle(color: AppColors.danger)),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushReplacementNamed(context, '/login');
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ==================== BOTTOM SHEET CONTENT ====================
class _BottomSheetContent extends StatelessWidget {
  final String title;
  final List<_SheetMenuItem> items;

  const _BottomSheetContent({required this.title, required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 5,
            margin: const EdgeInsets.only(bottom: 20),
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(5),
            ),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              title,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
          ),
          const SizedBox(height: 12),
          ...items.map((item) {
            return ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 2,
              ),
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF3E0),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: FaIcon(
                    item.icon,
                    size: 16,
                    color: AppColors.primaryDark,
                  ),
                ),
              ),
              title: Text(
                item.label,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDark,
                ),
              ),
              trailing: const Icon(
                Icons.chevron_right,
                color: AppColors.textGray,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              hoverColor: const Color(0xFFFFF8E1),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, item.route);
              },
            );
          }),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
