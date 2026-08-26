import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../theme/app_theme.dart';
import '../../widgets/shared_widgets.dart';

class EvaluateKpiScreen extends StatefulWidget {
  const EvaluateKpiScreen({super.key});

  @override
  State<EvaluateKpiScreen> createState() => _EvaluateKpiScreenState();
}

class _EvaluateKpiScreenState extends State<EvaluateKpiScreen> {
  String? _evaluatee;
  int _year = 2026;
  final _notesCtrl = TextEditingController();

  static const _questions = [
    'Kemampuan bekerja sama dengan anggota tim',
    'Komunikasi dalam tim',
    'Koordinasi dan kolaborasi',
    'Sikap profesional selama proyek berlangsung',
  ];

  final Map<String, int?> _scores = {};

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_evaluatee == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih anggota tim terlebih dahulu!'),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }
    final unanswered = _questions
        .where((question) => _scores[question] == null)
        .length;
    if (unanswered > 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$unanswered pertanyaan belum dijawab!'),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    final evaluator = prefs.getString('nama_karyawan') ?? 'Team Leader';
    final finalScore =
        _scores.values.fold<int>(0, (sum, score) => sum + score!) /
        _questions.length;
    await prefs.setString(
      'kpi_kerja_sama_evaluation',
      jsonEncode({
        'evaluatee': _evaluatee,
        'year': _year,
        'scores': _questions.map((question) => _scores[question]).toList(),
        'final_score': finalScore,
        'notes': _notesCtrl.text.trim(),
        'evaluator': evaluator,
        'evaluated_at': DateTime.now().toIso8601String(),
      }),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Evaluasi berhasil disimpan!'),
        backgroundColor: AppColors.success,
      ),
    );
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) Navigator.pop(context);
    });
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
              CbnHeader(
                title: 'Evaluasi KPI',
                subtitle: 'Penilaian Kerja Sama Tim',
                showBack: true,
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
                  children: [
                    FadeInUp(
                      duration: const Duration(milliseconds: 400),
                      child: CbnDropdownField<String>(
                        label: 'Anggota Tim (Evaluatee)',
                        value: _evaluatee,
                        items: const [
                          DropdownMenuItem(
                            value: 'Budi (Backend)',
                            child: Text('Budi (Backend)'),
                          ),
                          DropdownMenuItem(
                            value: 'Siti (Frontend)',
                            child: Text('Siti (Frontend)'),
                          ),
                          DropdownMenuItem(
                            value: 'Dewi (QA)',
                            child: Text('Dewi (QA)'),
                          ),
                          DropdownMenuItem(
                            value: 'Andi (Fullstack)',
                            child: Text('Andi (Fullstack)'),
                          ),
                        ],
                        onChanged: (v) => setState(() => _evaluatee = v),
                      ),
                    ),
                    const SizedBox(height: 20),
                    FadeInUp(
                      delay: const Duration(milliseconds: 100),
                      duration: const Duration(milliseconds: 400),
                      child: CbnDropdownField<int>(
                        label: 'Tahun Evaluasi',
                        value: _year,
                        items: const [
                          DropdownMenuItem(value: 2024, child: Text('2024')),
                          DropdownMenuItem(value: 2025, child: Text('2025')),
                          DropdownMenuItem(value: 2026, child: Text('2026')),
                        ],
                        onChanged: (v) => setState(() => _year = v ?? 2026),
                      ),
                    ),
                    const SizedBox(height: 4),
                    FadeInUp(
                      delay: const Duration(milliseconds: 200),
                      duration: const Duration(milliseconds: 400),
                      child: Container(
                        padding: const EdgeInsets.all(18),
                        decoration: AppDecorations.card,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'INDIKATOR YANG DINILAI',
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.primaryDark,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.8,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Kerja Sama Tim',
                              style: AppTextStyles.label.copyWith(fontSize: 16),
                            ),
                            const SizedBox(height: 4),
                            Text('Bobot 5%', style: AppTextStyles.bodyGray),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    FadeInUp(
                      delay: const Duration(milliseconds: 300),
                      duration: const Duration(milliseconds: 400),
                      child: Container(
                        padding: const EdgeInsets.all(18),
                        decoration: AppDecorations.card,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.checklist,
                                  color: AppColors.primaryDark,
                                  size: 16,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Kuesioner (Skala 1-4)',
                                  style: AppTextStyles.label.copyWith(
                                    fontSize: 13,
                                    color: AppColors.textGray,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            ..._questions.asMap().entries.map((entry) {
                              final question = entry.value;
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${entry.key + 1}. $question',
                                      style: AppTextStyles.body.copyWith(
                                        fontSize: 13,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [1, 2, 3, 4].map((val) {
                                        final isSelected =
                                            _scores[question] == val;
                                        return Expanded(
                                          child: GestureDetector(
                                            onTap: () => setState(
                                              () => _scores[question] = val,
                                            ),
                                            child: AnimatedContainer(
                                              duration: const Duration(
                                                milliseconds: 200,
                                              ),
                                              margin:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 3,
                                                  ),
                                              height: 40,
                                              decoration: BoxDecoration(
                                                gradient: isSelected
                                                    ? AppGradients.primary
                                                    : null,
                                                color: isSelected
                                                    ? null
                                                    : Colors.white,
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                                border: Border.all(
                                                  color: isSelected
                                                      ? AppColors.primaryDark
                                                      : AppColors.border,
                                                  width: 1.5,
                                                ),
                                              ),
                                              child: Center(
                                                child: Text(
                                                  '$val',
                                                  style: TextStyle(
                                                    color: isSelected
                                                        ? Colors.white
                                                        : AppColors.textDark,
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 14,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Kurang',
                                          style: AppTextStyles.caption.copyWith(
                                            fontSize: 9,
                                          ),
                                        ),
                                        Text(
                                          'Sangat Baik',
                                          style: AppTextStyles.caption.copyWith(
                                            fontSize: 9,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              );
                            }),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    FadeInUp(
                      delay: const Duration(milliseconds: 300),
                      duration: const Duration(milliseconds: 400),
                      child: CbnInputField(
                        label: 'Catatan Evaluasi (Opsional)',
                        hint: 'Tambahkan catatan/umpan balik...',
                        controller: _notesCtrl,
                        maxLines: 3,
                      ),
                    ),
                    const SizedBox(height: 30),
                    GradientButton(
                      text: 'Simpan Penilaian',
                      onPressed: _submit,
                    ),
                    const SizedBox(height: 12),
                    OutlineButton(
                      text: 'Batal',
                      onPressed: () => Navigator.pop(context),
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
}
