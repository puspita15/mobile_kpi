import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:animate_do/animate_do.dart';
import '../../theme/app_theme.dart';
import '../../widgets/shared_widgets.dart';

class KpiRiwayatScreen extends StatelessWidget {
  const KpiRiwayatScreen({super.key});

  final List<Map<String, dynamic>> _items = const [
    {
      'period': 'Agustus 2026',
      'score': 85,
      'grade': 'A - Sangat Baik',
      'isGood': true,
      'items': [
        {'label': 'Disiplin Kehadiran', 'score': 92, 'isGood': true},
        {'label': 'Penyelesaian Proyek', 'score': 88, 'isGood': true},
        {'label': 'Ketepatan Deadline', 'score': 78, 'isGood': false},
        {'label': 'Kualitas Kerja', 'score': 85, 'isGood': true},
      ],
    },
    {
      'period': 'Juli 2026',
      'score': 80,
      'grade': 'B - Baik',
      'isGood': true,
      'items': [
        {'label': 'Disiplin Kehadiran', 'score': 88, 'isGood': true},
        {'label': 'Penyelesaian Proyek', 'score': 82, 'isGood': true},
        {'label': 'Ketepatan Deadline', 'score': 70, 'isGood': false},
        {'label': 'Kualitas Kerja', 'score': 80, 'isGood': true},
      ],
    },
    {
      'period': 'Juni 2026',
      'score': 72,
      'grade': 'C - Cukup',
      'isGood': false,
      'items': [
        {'label': 'Disiplin Kehadiran', 'score': 75, 'isGood': false},
        {'label': 'Penyelesaian Proyek', 'score': 70, 'isGood': false},
        {'label': 'Ketepatan Deadline', 'score': 65, 'isGood': false},
        {'label': 'Kualitas Kerja', 'score': 78, 'isGood': false},
      ],
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: AppDecorations.background,
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              CbnHeader(
                title: 'Riwayat KPI',
                subtitle: 'Rekap KPI per Periode',
                showBack: true,
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
                  children: _items.asMap().entries.map((e) {
                    final idx = e.key;
                    final item = e.value;
                    return FadeInUp(
                      delay: Duration(milliseconds: idx * 150),
                      duration: const Duration(milliseconds: 500),
                      child: _KpiPeriodCard(item: item),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _KpiPeriodCard extends StatefulWidget {
  final Map<String, dynamic> item;
  const _KpiPeriodCard({required this.item});

  @override
  State<_KpiPeriodCard> createState() => _KpiPeriodCardState();
}

class _KpiPeriodCardState extends State<_KpiPeriodCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final isGood = item['isGood'] as bool;
    final score = item['score'] as int;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: AppDecorations.card,
      child: Column(
        children: [
          // Header row
          GestureDetector(
            onTap: () => setState(() => _expanded = !_expanded),
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      gradient: isGood
                          ? AppGradients.success
                          : AppGradients.danger,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        '$score',
                        style: AppTextStyles.button.copyWith(fontSize: 18),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item['period'] as String,
                          style: AppTextStyles.body.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: isGood
                                ? AppColors.success.withOpacity(0.1)
                                : AppColors.danger.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            item['grade'] as String,
                            style: AppTextStyles.caption.copyWith(
                              color: isGood
                                  ? AppColors.success
                                  : AppColors.danger,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    _expanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: AppColors.textGray,
                  ),
                ],
              ),
            ),
          ),

          // Expandable detail
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
              child: Column(
                children: [
                  const Divider(color: AppColors.border),
                  const SizedBox(height: 10),
                  ...(item['items'] as List).map<Widget>((sub) {
                    final subScore = sub['score'] as int;
                    final subIsGood = sub['isGood'] as bool;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                sub['label'] as String,
                                style: AppTextStyles.body.copyWith(
                                  fontSize: 13,
                                ),
                              ),
                              Text(
                                '$subScore/100',
                                style: AppTextStyles.caption.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: subIsGood
                                      ? AppColors.success
                                      : AppColors.danger,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: subScore / 100,
                              minHeight: 6,
                              backgroundColor: Colors.grey[200],
                              valueColor: AlwaysStoppedAnimation(
                                subIsGood
                                    ? AppColors.success
                                    : AppColors.danger,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
            crossFadeState: _expanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 300),
          ),
        ],
      ),
    );
  }
}
