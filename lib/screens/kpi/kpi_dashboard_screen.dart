import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../theme/app_theme.dart';

class KpiDashboardScreen extends StatelessWidget {
  const KpiDashboardScreen({super.key});

  static final List<Map<String, dynamic>> _indicators = [
    {
      'title': 'Disiplin Kehadiran',
      'score': 92,
      'weight': '15%',
      'color': Color(0xFF4CAF50),
      'color2': Color(0xFF2E7D32),
      'icon': FontAwesomeIcons.calendarCheck,
    },
    {
      'title': 'Penyelesaian Proyek',
      'score': 88,
      'weight': '35%',
      'color': Color(0xFF2196F3),
      'color2': Color(0xFF1976D2),
      'icon': FontAwesomeIcons.listCheck,
    },
    {
      'title': 'Ketepatan Deadline',
      'score': 78,
      'weight': '25%',
      'color': Color(0xFFFF9800),
      'color2': Color(0xFFF57C00),
      'icon': FontAwesomeIcons.clock,
    },
    {
      'title': 'Kualitas Kerja',
      'score': 85,
      'weight': '15%',
      'color': Color(0xFF9C27B0),
      'color2': Color(0xFF7B1FA2),
      'icon': FontAwesomeIcons.gem,
    },
    {
      'title': 'Double Job',
      'score': 90,
      'weight': '5%',
      'color': Color(0xFF00BCD4),
      'color2': Color(0xFF0097A7),
      'icon': FontAwesomeIcons.layerGroup,
    },
    {
      'title': 'Kerja Sama Tim',
      'score': 82,
      'weight': '5%',
      'color': Color(0xFFE91E63),
      'color2': Color(0xFFC2185B),
      'icon': FontAwesomeIcons.users,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFFFFCF7), Color(0xFFFFF5E9), Color(0xFFF8F8F5)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 16, 4),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back_rounded),
                        color: AppColors.textDark,
                        tooltip: 'Kembali',
                      ),
                      Expanded(
                        child: Text(
                          'KPI Saya',
                          style: AppTextStyles.heading.copyWith(fontSize: 20),
                        ),
                      ),
                    ],
                  ),
                ),
                TabBar(
                  labelColor: AppColors.primaryDark,
                  unselectedLabelColor: AppColors.textGray,
                  labelStyle: AppTextStyles.label.copyWith(fontSize: 11),
                  unselectedLabelStyle: AppTextStyles.caption.copyWith(
                    fontSize: 11,
                  ),
                  labelPadding: EdgeInsets.zero,
                  indicatorColor: AppColors.primaryDark,
                  indicatorWeight: 2,
                  dividerColor: AppColors.border,
                  tabs: const [
                    Tab(child: FittedBox(child: Text('Ringkasan'))),
                    Tab(child: FittedBox(child: Text('Indikator'))),
                    Tab(child: FittedBox(child: Text('Riwayat'))),
                  ],
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: TabBarView(
                    children: [
                      _buildMainSummaryTab(),
                      _buildMainIndicatorTab(context),
                      _buildMainHistoryTab(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMainSummaryTab() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        _buildOverallScoreCard(),
        const SizedBox(height: 12),
        _buildOverallSummary(),
      ],
    );
  }

  Widget _buildMainIndicatorTab(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Text(
          'Indikator KPI',
          style: AppTextStyles.label.copyWith(fontSize: 15),
        ),
        const SizedBox(height: 10),
        ..._indicators.map(
          (indicator) => _buildIndicatorItem(context, indicator),
        ),
      ],
    );
  }

  Widget _buildMainHistoryTab() {
    return const _OverallKpiHistoryTab();
  }

  Widget _buildOverallScoreCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: AppDecorations.cardLarge,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Skor KPI Keseluruhan',
            style: AppTextStyles.label.copyWith(fontSize: 15),
          ),
          const SizedBox(height: 8),
          Text(
            'Data belum tersedia',
            style: AppTextStyles.heading.copyWith(
              fontSize: 28,
              color: AppColors.textGray,
            ),
          ),
          const SizedBox(height: 8),
          Text('Status: Data belum tersedia', style: AppTextStyles.bodyGray),
          const SizedBox(height: 4),
          Text('Periode: Data belum tersedia', style: AppTextStyles.bodyGray),
        ],
      ),
    );
  }

  Widget _buildOverallSummary() {
    final count = _indicators.length;
    final totalWeight = _indicators.fold<int>(
      0,
      (sum, indicator) =>
          sum + int.parse((indicator['weight'] as String).replaceAll('%', '')),
    );
    final averageScore =
        _indicators.fold<int>(
          0,
          (sum, indicator) => sum + (indicator['score'] as int),
        ) /
        count;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppDecorations.card,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Ringkasan KPI',
            style: AppTextStyles.label.copyWith(fontSize: 15),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _overallMetric('Total Bobot', '$totalWeight%')),
              Expanded(child: _overallMetric('Jumlah Indikator', '$count')),
              Expanded(
                child: _overallMetric(
                  'Pencapaian Rata-rata',
                  '${averageScore.toStringAsFixed(0)}%',
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text('Performa KPI', style: AppTextStyles.label),
          const SizedBox(height: 4),
          Text(
            'Status mengikuti pencapaian tiap indikator KPI.',
            style: AppTextStyles.bodyGray,
          ),
        ],
      ),
    );
  }

  Widget _overallMetric(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.caption),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppTextStyles.label.copyWith(fontSize: 12),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _buildIndicatorItem(
    BuildContext context,
    Map<String, dynamic> indicator,
  ) {
    final title = _indicatorDisplayTitle(indicator['title'] as String);
    final score = indicator['score'] as int;
    final status = score >= 90
        ? 'Sangat baik'
        : score >= 80
        ? 'Baik'
        : 'Perlu fokus';
    final color = indicator['color'] as Color;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => KpiIndicatorDetailScreen(indicator: indicator),
            ),
          ),
          child: Ink(
            padding: const EdgeInsets.all(14),
            decoration: AppDecorations.card,
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.11),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Center(
                    child: FaIcon(
                      indicator['icon'] as FaIconData,
                      size: 17,
                      color: color,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.body.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Bobot ${indicator['weight']}',
                        style: AppTextStyles.caption,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Status: $status',
                        style: AppTextStyles.caption.copyWith(color: color),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '$score',
                  style: AppTextStyles.label.copyWith(
                    color: color,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.textGray,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _indicatorDisplayTitle(String title) {
    if (title == 'Double Job') {
      return 'Kontribusi Tambahan (Double Job)';
    }
    return title;
  }
}

class _OverallKpiHistoryTab extends StatefulWidget {
  const _OverallKpiHistoryTab();

  @override
  State<_OverallKpiHistoryTab> createState() => _OverallKpiHistoryTabState();
}

class _OverallKpiHistoryTabState extends State<_OverallKpiHistoryTab> {
  String _period = 'Bulanan';

  @override
  Widget build(BuildContext context) {
    final year = DateTime.now().year;
    final isMonthly = _period == 'Bulanan';

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Text('Riwayat KPI', style: AppTextStyles.label.copyWith(fontSize: 15)),
        const SizedBox(height: 5),
        Text(
          'Riwayat seluruh penilaian KPI karyawan berdasarkan periode.',
          style: AppTextStyles.bodyGray,
        ),
        const SizedBox(height: 12),
        _buildYearSelector(year),
        const SizedBox(height: 12),
        _buildPeriodFilter(),
        const SizedBox(height: 16),
        _buildEmptyState(year, isMonthly),
      ],
    );
  }

  Widget _buildYearSelector(int year) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.primaryLight.withOpacity(0.12),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.primaryLight.withOpacity(0.35)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Tahun $year',
              style: AppTextStyles.label.copyWith(color: AppColors.primaryDark),
            ),
            const SizedBox(width: 6),
            const Icon(
              Icons.calendar_today_rounded,
              size: 15,
              color: AppColors.primaryDark,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPeriodFilter() {
    return Row(
      children: ['Bulanan', 'Tahunan'].map((period) {
        final isSelected = period == _period;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: period == 'Bulanan' ? 6 : 0),
            child: ChoiceChip(
              label: Text(period),
              selected: isSelected,
              onSelected: (_) => setState(() => _period = period),
              labelStyle: AppTextStyles.caption.copyWith(
                color: isSelected ? AppColors.primaryDark : AppColors.textGray,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              ),
              backgroundColor: Colors.white.withOpacity(0.72),
              selectedColor: AppColors.primaryLight.withOpacity(0.16),
              side: BorderSide(
                color: isSelected ? AppColors.primaryDark : AppColors.border,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              showCheckmark: false,
              padding: const EdgeInsets.symmetric(vertical: 3),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildEmptyState(int year, bool isMonthly) {
    final detail = isMonthly
        ? 'Belum terdapat data riwayat KPI bulanan untuk tahun $year.'
        : 'Belum terdapat data riwayat KPI tahunan.';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.94),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.primaryLight.withOpacity(0.5)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withOpacity(0.06),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          const Icon(
            Icons.timeline_rounded,
            size: 30,
            color: AppColors.textGray,
          ),
          const SizedBox(height: 10),
          Text(
            'Riwayat KPI belum tersedia',
            style: AppTextStyles.label.copyWith(fontSize: 14),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            detail,
            style: AppTextStyles.body.copyWith(color: AppColors.textGray),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class KpiIndicatorDetailScreen extends StatefulWidget {
  final Map<String, dynamic> indicator;

  const KpiIndicatorDetailScreen({super.key, required this.indicator});

  @override
  State<KpiIndicatorDetailScreen> createState() =>
      _KpiIndicatorDetailScreenState();
}

class _KpiIndicatorDetailScreenState extends State<KpiIndicatorDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late String _historyPeriod;
  Map<String, dynamic>? _teamEvaluation;

  bool get _showsAssessmentTab => widget.indicator['title'] == 'Kerja Sama Tim';

  @override
  void initState() {
    super.initState();
    _historyPeriod = _historyPeriods.first;
    _tabController = TabController(
      length: _showsAssessmentTab ? 3 : 2,
      vsync: this,
    );
    _loadTeamEvaluation();
  }

  Future<void> _loadTeamEvaluation() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString('kpi_kerja_sama_evaluation');
    if (!mounted || stored == null) return;
    setState(
      () => _teamEvaluation = jsonDecode(stored) as Map<String, dynamic>,
    );
  }

  List<String> get _historyPeriods =>
      _historyPeriodsFor(widget.indicator['title'] as String);

  List<String> _historyPeriodsFor(String title) {
    switch (title) {
      case 'Disiplin Kehadiran':
        return ['Harian', 'Mingguan', 'Bulanan', 'Tahunan'];
      case 'Penyelesaian Proyek':
        return ['Bulanan', 'Tahunan'];
      case 'Ketepatan Deadline':
      case 'Kualitas Kerja':
      case 'Double Job':
      case 'Kerja Sama Tim':
        return ['Mingguan', 'Bulanan', 'Tahunan'];
      default:
        return ['Tahunan'];
    }
  }

  String _historyType(String title) {
    switch (title) {
      case 'Disiplin Kehadiran':
        return 'Riwayat Kehadiran';
      case 'Penyelesaian Proyek':
        return 'Riwayat Penyelesaian Proyek';
      case 'Ketepatan Deadline':
        return 'Riwayat Deadline';
      case 'Kualitas Kerja':
        return 'Riwayat Evaluasi';
      case 'Double Job':
        return 'Riwayat Penugasan Tambahan';
      case 'Kerja Sama Tim':
        return 'Riwayat Evaluasi Tim';
      default:
        return 'Riwayat belum tersedia';
    }
  }

  List<String> _indicatorAspects(String title) {
    switch (title) {
      case 'Disiplin Kehadiran':
        return [
          'Ketepatan waktu kehadiran',
          'Tingkat kehadiran',
          'Kepatuhan terhadap aturan WFO, WFA, dan SPPD',
          'Alasan keterlambatan yang disetujui HR',
        ];
      case 'Penyelesaian Proyek':
        return [
          'Persentase tugas yang selesai',
          'Jumlah tugas yang diselesaikan',
          'Pencapaian target proyek',
          'Status penyelesaian proyek',
        ];
      case 'Ketepatan Deadline':
        return [
          'Ketepatan waktu penyelesaian tugas',
          'Jumlah keterlambatan penyelesaian tugas',
          'Kepatuhan terhadap target waktu yang ditetapkan',
        ];
      case 'Kualitas Kerja':
        return [
          'Kualitas hasil pekerjaan',
          'Ketelitian dalam bekerja',
          'Kemampuan menyelesaikan masalah (Problem Solving)',
          'Tanggung jawab terhadap pekerjaan',
        ];
      case 'Double Job':
        return [
          'Kesediaan membantu proyek lain',
          'Jumlah penugasan tambahan yang diselesaikan',
          'Kontribusi pada proyek tambahan',
        ];
      case 'Kerja Sama Tim':
        return [
          'Kemampuan bekerja sama dengan anggota tim',
          'Komunikasi dalam tim',
          'Koordinasi dan kolaborasi',
          'Sikap profesional selama proyek berlangsung',
        ];
      default:
        return const [];
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final indicator = widget.indicator;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFFFFCF7), Color(0xFFFFF5E9), Color(0xFFF8F8F5)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _buildDetailHeader(),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 14),
                child: _buildKpiIdentity(indicator),
              ),
              _buildDetailTabs(),
              const SizedBox(height: 8),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildOverviewTab(),
                    if (_showsAssessmentTab) _buildAssessmentTab(),
                    _buildHistoryTab(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back_rounded),
            color: AppColors.textDark,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints.tightFor(width: 40, height: 40),
            tooltip: 'Kembali',
          ),
          const SizedBox(width: 8),
          Text(
            'Detail KPI',
            style: AppTextStyles.heading.copyWith(fontSize: 20),
          ),
        ],
      ),
    );
  }

  Widget _buildKpiIdentity(Map<String, dynamic> indicator) {
    final score = indicator['score'] as int;
    final status = score >= 90
        ? 'Sangat baik'
        : score >= 80
        ? 'Baik'
        : 'Perlu fokus';
    final color = indicator['color'] as Color;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.92),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withOpacity(0.07),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.success.withOpacity(0.10),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Center(
              child: FaIcon(
                indicator['icon'] as FaIconData,
                size: 21,
                color: color,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  indicator['title'] as String,
                  style: AppTextStyles.label.copyWith(fontSize: 15),
                ),
                const SizedBox(height: 4),
                Text(
                  'Bobot ${indicator['weight']}',
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$score',
                style: AppTextStyles.heading.copyWith(
                  fontSize: 31,
                  color: color,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.success.withOpacity(0.11),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.success,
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

  Widget _buildDetailTabs() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: TabBar(
        controller: _tabController,
        labelColor: AppColors.primaryDark,
        unselectedLabelColor: AppColors.textGray,
        labelStyle: AppTextStyles.label.copyWith(fontSize: 11),
        unselectedLabelStyle: AppTextStyles.label.copyWith(fontSize: 11),
        labelPadding: EdgeInsets.zero,
        indicatorColor: AppColors.primaryDark,
        indicatorWeight: 2,
        dividerColor: AppColors.border,
        tabs: [
          const Tab(child: FittedBox(child: Text('Ringkasan'))),
          if (_showsAssessmentTab)
            const Tab(child: FittedBox(child: Text('Penilaian'))),
          const Tab(child: FittedBox(child: Text('Riwayat'))),
        ],
      ),
    );
  }

  // ==================== OVERVIEW TAB ====================
  Widget _buildOverviewTab() {
    final indicator = widget.indicator;
    final score = indicator['score'] as int;
    final status = score >= 90
        ? 'Sangat baik'
        : score >= 80
        ? 'Baik'
        : 'Perlu fokus';

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        _buildSummaryAchievementCard(indicator, score, status),
        const SizedBox(height: 12),
        _buildSummaryInfoCard(
          title: 'Deskripsi KPI',
          icon: FontAwesomeIcons.circleInfo,
          child: Text(
            indicator['description'] as String? ??
                'Deskripsi KPI belum tersedia pada data indikator.',
            style: AppTextStyles.body.copyWith(color: AppColors.textGray),
          ),
        ),
        const SizedBox(height: 12),
        _buildSummaryCalculationCard(indicator),
      ],
    );
  }

  Widget _buildSummaryAchievementCard(
    Map<String, dynamic> indicator,
    int score,
    String status,
  ) {
    final target = indicator['target'];
    final hasTarget = target != null;
    final isOnTarget = hasTarget && score >= (target as num).toInt();

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.94),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.primaryLight.withOpacity(0.5)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withOpacity(0.06),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Capaian KPI',
            style: AppTextStyles.label.copyWith(fontSize: 15),
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final gaugeSize = constraints.maxWidth < 330 ? 104.0 : 116.0;
              return Column(
                children: [
                  SizedBox(
                    width: gaugeSize,
                    height: gaugeSize,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox.square(
                          dimension: gaugeSize,
                          child: CircularProgressIndicator(
                            value: score / 100,
                            strokeWidth: 10,
                            backgroundColor: const Color(0xFFE9ECEB),
                            valueColor: AlwaysStoppedAnimation(
                              indicator['color'] as Color,
                            ),
                            strokeCap: StrokeCap.round,
                          ),
                        ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '$score',
                              style: AppTextStyles.heading.copyWith(
                                fontSize: 30,
                                color: AppColors.success,
                              ),
                            ),
                            Text('/100', style: AppTextStyles.caption),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _buildSummaryMetric(
                          'Kategori',
                          status,
                          AppColors.success,
                        ),
                      ),
                      Expanded(
                        child: _buildSummaryMetric(
                          'Pencapaian',
                          '$score%',
                          AppColors.success,
                        ),
                      ),
                      Expanded(
                        child: _buildSummaryMetric(
                          'Target',
                          hasTarget ? '$target' : 'Belum tersedia',
                          hasTarget ? AppColors.textDark : AppColors.textGray,
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: (isOnTarget ? AppColors.success : AppColors.primaryDark)
                  .withOpacity(0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  hasTarget
                      ? (isOnTarget
                            ? Icons.check_circle_rounded
                            : Icons.info_rounded)
                      : Icons.info_rounded,
                  size: 18,
                  color: hasTarget && isOnTarget
                      ? AppColors.success
                      : AppColors.primaryDark,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    hasTarget
                        ? (isOnTarget
                              ? 'Capaian memenuhi target.'
                              : 'Capaian belum mencapai target.')
                        : 'Target KPI belum tersedia pada data indikator.',
                    style: AppTextStyles.body.copyWith(
                      fontSize: 12,
                      color: hasTarget && isOnTarget
                          ? AppColors.success
                          : AppColors.primaryDark,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryMetric(String label, String value, Color valueColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: Column(
        children: [
          Text(
            label,
            style: AppTextStyles.caption,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppTextStyles.label.copyWith(
              color: valueColor,
              fontSize: 12,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryInfoCard({
    required String title,
    required FaIconData icon,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppDecorations.card,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              FaIcon(icon, size: 14, color: AppColors.primaryDark),
              const SizedBox(width: 8),
              Text(title, style: AppTextStyles.label.copyWith(fontSize: 14)),
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }

  Widget _buildSummaryCalculationCard(Map<String, dynamic> indicator) {
    final formula = indicator['formula'] as String?;
    final breakdown = indicator['breakdown'];

    return _buildSummaryInfoCard(
      title: 'Perhitungan',
      icon: FontAwesomeIcons.calculator,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primaryLight.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              formula ?? 'Formula KPI belum tersedia pada data indikator.',
              style: AppTextStyles.body.copyWith(
                color: AppColors.primaryDark,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 10),
          if (breakdown is Map<String, dynamic>)
            ...breakdown.entries.map(
              (entry) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('•  '),
                    Expanded(
                      child: Text(
                        '${entry.key}: ${entry.value}',
                        style: AppTextStyles.body,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            Text(
              'Rincian perhitungan belum tersedia pada data indikator.',
              style: AppTextStyles.caption.copyWith(fontSize: 12),
            ),
        ],
      ),
    );
  }

  Widget _buildAssessmentTab() {
    final indicator = widget.indicator;
    if (indicator['title'] == 'Kerja Sama Tim') {
      return _buildTeamAssessmentTab(indicator);
    }
    return const SizedBox.shrink();
  }

  Widget _buildTeamAssessmentTab(Map<String, dynamic> indicator) {
    final scores = (_teamEvaluation?['scores'] as List?)
        ?.map((score) => (score as num).toInt())
        .toList();
    final hasEvaluation = scores != null && scores.length == 4;
    final aspects = _indicatorAspects('Kerja Sama Tim');

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        _buildTeamAssessmentComponentsCard(aspects, scores),
        const SizedBox(height: 12),
        if (hasEvaluation) ...[
          _buildTeamEvaluationNoteCard(),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: AppDecorations.card,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Periode Penilaian', style: AppTextStyles.label),
                Text(
                  '${_teamEvaluation!['year']}',
                  style: AppTextStyles.label.copyWith(
                    color: AppColors.primaryDark,
                  ),
                ),
              ],
            ),
          ),
        ] else
          Text(
            'Belum ada evaluasi Kerja Sama Tim yang tersimpan.',
            style: AppTextStyles.bodyGray,
          ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: AppDecorations.card,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total Penilaian', style: AppTextStyles.label),
              Text(
                hasEvaluation
                    ? '${_teamEvaluation!['final_score']}/4'
                    : 'Data belum tersedia',
                style: AppTextStyles.heading.copyWith(
                  fontSize: 20,
                  color: indicator['color'] as Color,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTeamAssessmentComponentsCard(
    List<String> aspects,
    List<int>? scores,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppDecorations.card,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Penilaian Komponen',
            style: AppTextStyles.label.copyWith(fontSize: 15),
          ),
          const SizedBox(height: 12),
          ...aspects.asMap().entries.map(
            (entry) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: Text(entry.value, style: AppTextStyles.body)),
                  const SizedBox(width: 12),
                  Text(
                    scores == null
                        ? 'Data belum tersedia'
                        : '${scores[entry.key]}/4',
                    style: AppTextStyles.label.copyWith(
                      color: AppColors.primaryDark,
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

  Widget _buildTeamEvaluationNoteCard() {
    final notes = (_teamEvaluation?['notes'] as String?)?.trim() ?? '';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppDecorations.card,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Catatan Evaluasi',
            style: AppTextStyles.label.copyWith(fontSize: 15),
          ),
          const SizedBox(height: 8),
          Text(
            notes.isEmpty ? 'Tidak ada catatan evaluasi.' : '"$notes"',
            style: AppTextStyles.body.copyWith(color: AppColors.textGray),
          ),
        ],
      ),
    );
  }

  // ==================== HISTORY TAB ====================
  Widget _buildHistoryTab() {
    final title = _historyType(widget.indicator['title'] as String);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Text(title, style: AppTextStyles.label.copyWith(fontSize: 15)),
        const SizedBox(height: 12),
        _buildHistoryPeriodFilter(),
        const SizedBox(height: 12),
        _buildHistoryEmptyState(title),
      ],
    );
  }

  Widget _buildHistoryPeriodFilter() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _historyPeriods.map((period) {
          final isSelected = period == _historyPeriod;
          return Padding(
            padding: const EdgeInsets.only(right: 7),
            child: ChoiceChip(
              label: Text(period),
              selected: isSelected,
              onSelected: (_) => setState(() => _historyPeriod = period),
              labelStyle: AppTextStyles.caption.copyWith(
                color: isSelected ? AppColors.primaryDark : AppColors.textGray,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              ),
              backgroundColor: Colors.white.withOpacity(0.7),
              selectedColor: AppColors.primaryLight.withOpacity(0.16),
              side: BorderSide(
                color: isSelected ? AppColors.primaryDark : AppColors.border,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              showCheckmark: false,
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildHistoryEmptyState(String title) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      decoration: AppDecorations.card,
      child: Column(
        children: [
          const Icon(
            Icons.timeline_rounded,
            size: 30,
            color: AppColors.textGray,
          ),
          const SizedBox(height: 10),
          Text(
            '$title belum tersedia',
            style: AppTextStyles.label.copyWith(fontSize: 14),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 5),
          Text(
            'Data riwayat ${title.toLowerCase()} untuk periode $_historyPeriod belum tersedia.',
            style: AppTextStyles.body.copyWith(color: AppColors.textGray),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
