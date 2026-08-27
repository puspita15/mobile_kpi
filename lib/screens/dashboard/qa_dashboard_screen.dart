import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:animate_do/animate_do.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/shared_widgets.dart';

class QaDashboardScreen extends StatelessWidget {
  const QaDashboardScreen({super.key});

  // Helper untuk font Plus Jakarta Sans khusus Dashboard
  static TextStyle _plusJakartaSans({
    double? fontSize,
    FontWeight? fontWeight,
    Color? color,
    double? height,
  }) {
    return GoogleFonts.plusJakartaSans(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
    );
  }

  // Helper untuk mengubah AppTextStyles menjadi Plus Jakarta Sans
  static TextStyle _dashboardTextStyle(TextStyle baseStyle) {
    return GoogleFonts.plusJakartaSans(
      fontSize: baseStyle.fontSize,
      fontWeight: baseStyle.fontWeight,
      color: baseStyle.color,
      height: baseStyle.height,
    );
  }

  final List<Map<String, dynamic>> _bugs = const [
    {
      'title': 'Login page tidak responsif di iOS',
      'severity': 'High',
      'status': 'Open',
      'reporter': 'Dewi',
    },
    {
      'title': 'Chart KPI tidak muncul di Safari',
      'severity': 'Medium',
      'status': 'In Progress',
      'reporter': 'Dewi',
    },
    {
      'title': 'Tombol submit presensi double click',
      'severity': 'Low',
      'status': 'Fixed',
      'reporter': 'Andi',
    },
    {
      'title': 'Notifikasi push tidak masuk Android',
      'severity': 'High',
      'status': 'Open',
      'reporter': 'Dewi',
    },
    {
      'title': 'Dropdown kategori kosong saat refresh',
      'severity': 'Medium',
      'status': 'Fixed',
      'reporter': 'Siti',
    },
  ];

  Color _severityColor(String s) {
    switch (s) {
      case 'High':
        return AppColors.danger;
      case 'Medium':
        return AppColors.warning;
      default:
        return AppColors.info;
    }
  }

  Color _statusColor(String s) {
    switch (s) {
      case 'Fixed':
        return AppColors.success;
      case 'In Progress':
        return AppColors.primaryDark;
      default:
        return AppColors.danger;
    }
  }

  @override
  Widget build(BuildContext context) {
    final openCount = _bugs.where((b) => b['status'] == 'Open').length;
    final fixedCount = _bugs.where((b) => b['status'] == 'Fixed').length;
    final wipCount = _bugs.where((b) => b['status'] == 'In Progress').length;

    return Scaffold(
      body: Container(
        decoration: AppDecorations.background,
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              CbnHeader(
                title: 'QA Dashboard',
                subtitle: 'Quality Assurance Monitor',
                showBack: true,
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
                  children: [
                    // Stats row
                    FadeInDown(
                      duration: const Duration(milliseconds: 500),
                      child: Row(
                        children: [
                          _statCard(
                            'Total Bug',
                            '${_bugs.length}',
                            AppColors.primaryDark,
                          ),
                          const SizedBox(width: 10),
                          _statCard('Open', '$openCount', AppColors.danger),
                          const SizedBox(width: 10),
                          _statCard('Fixed', '$fixedCount', AppColors.success),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Pie chart
                    FadeIn(
                      delay: const Duration(milliseconds: 200),
                      duration: const Duration(milliseconds: 600),
                      child: Container(
                        height: 180,
                        padding: const EdgeInsets.all(16),
                        decoration: AppDecorations.card,
                        child: Row(
                          children: [
                            Expanded(
                              child: PieChart(
                                PieChartData(
                                  sectionsSpace: 2,
                                  centerSpaceRadius: 40,
                                  sections: [
                                    PieChartSectionData(
                                      value: openCount.toDouble(),
                                      color: AppColors.danger,
                                      title: '$openCount Open',
                                      radius: 50,
                                      titleStyle: _plusJakartaSans(
                                        color: Colors.white,
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    PieChartSectionData(
                                      value: wipCount.toDouble(),
                                      color: AppColors.primaryDark,
                                      title: '$wipCount WIP',
                                      radius: 50,
                                      titleStyle: _plusJakartaSans(
                                        color: Colors.white,
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    PieChartSectionData(
                                      value: fixedCount.toDouble(),
                                      color: AppColors.success,
                                      title: '$fixedCount Fixed',
                                      radius: 50,
                                      titleStyle: _plusJakartaSans(
                                        color: Colors.white,
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _legendItem(AppColors.danger, 'Open'),
                                const SizedBox(height: 8),
                                _legendItem(
                                  AppColors.primaryDark,
                                  'In Progress',
                                ),
                                const SizedBox(height: 8),
                                _legendItem(AppColors.success, 'Fixed'),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Bug list
                    Row(
                      children: [
                        const FaIcon(
                          FontAwesomeIcons.bug,
                          size: 14,
                          color: AppColors.primaryDark,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Daftar Bug',
                          style: _plusJakartaSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textDark,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ..._bugs.asMap().entries.map((e) {
                      final bug = e.value;
                      return FadeInUp(
                        delay: Duration(milliseconds: e.key * 100),
                        duration: const Duration(milliseconds: 400),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: AppDecorations.card,
                          child: Row(
                            children: [
                              Container(
                                width: 8,
                                height: 60,
                                decoration: BoxDecoration(
                                  color: _severityColor(
                                    bug['severity'] as String,
                                  ),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      bug['title'] as String,
                                      style: _plusJakartaSans(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textDark,
                                        height: 1.35,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Text(
                                          'Reporter: ${bug['reporter']}',
                                          style: _plusJakartaSans(
                                            fontSize: 11,
                                            color: AppColors.textGray,
                                          ),
                                        ),
                                        const Spacer(),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: _statusColor(
                                              bug['status'] as String,
                                            ).withOpacity(0.1),
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          child: Text(
                                            bug['status'] as String,
                                            style: _plusJakartaSans(
                                              color: _statusColor(
                                                bug['status'] as String,
                                              ),
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statCard(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: _plusJakartaSans(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(label, style: _plusJakartaSans(
              fontSize: 11,
              color: AppColors.textGray,
            )),
          ],
        ),
      ),
    );
  }

  Widget _legendItem(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: _plusJakartaSans(
          fontSize: 11,
          color: AppColors.textGray,
        )),
      ],
    );
  }
}
