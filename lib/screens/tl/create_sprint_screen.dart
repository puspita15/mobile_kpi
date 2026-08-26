import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import '../../theme/app_theme.dart';
import '../../widgets/shared_widgets.dart';

class CreateSprintScreen extends StatefulWidget {
  const CreateSprintScreen({super.key});

  @override
  State<CreateSprintScreen> createState() => _CreateSprintScreenState();
}

class _CreateSprintScreenState extends State<CreateSprintScreen> {
  final _nameCtrl = TextEditingController();
  final _goalCtrl = TextEditingController();
  final _startCtrl = TextEditingController(text: '01 Agustus 2026');
  final _endCtrl = TextEditingController(text: '15 Agustus 2026');
  String _project = 'Aplikasi & Web KPI';

  @override
  void dispose() {
    _nameCtrl.dispose();
    _goalCtrl.dispose();
    _startCtrl.dispose();
    _endCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (_nameCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nama sprint wajib diisi!'),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Sprint berhasil dibuat!'),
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
                title: 'Buat Sprint Baru',
                subtitle: 'Form pembuatan sprint (TL)',
                showBack: true,
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
                  children: [
                    FadeInUp(
                      duration: const Duration(milliseconds: 400),
                      child: CbnDropdownField<String>(
                        label: 'Proyek',
                        value: _project,
                        items: const [
                          DropdownMenuItem(
                            value: 'Aplikasi & Web KPI',
                            child: Text('Aplikasi & Web KPI'),
                          ),
                          DropdownMenuItem(
                            value: 'Sistem Presensi',
                            child: Text('Sistem Presensi'),
                          ),
                          DropdownMenuItem(
                            value: 'Dashboard Analytics',
                            child: Text('Dashboard Analytics'),
                          ),
                        ],
                        onChanged: (v) => setState(
                          () => _project = v ?? 'Aplikasi & Web KPI',
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    FadeInUp(
                      delay: const Duration(milliseconds: 100),
                      duration: const Duration(milliseconds: 400),
                      child: CbnInputField(
                        label: 'Nama Sprint',
                        hint: 'Contoh: Sprint 15',
                        controller: _nameCtrl,
                      ),
                    ),
                    const SizedBox(height: 20),
                    FadeInUp(
                      delay: const Duration(milliseconds: 150),
                      duration: const Duration(milliseconds: 400),
                      child: CbnInputField(
                        label: 'Sprint Goal',
                        hint: 'Apa target sprint ini?',
                        controller: _goalCtrl,
                        maxLines: 2,
                      ),
                    ),
                    const SizedBox(height: 20),
                    FadeInUp(
                      delay: const Duration(milliseconds: 200),
                      duration: const Duration(milliseconds: 400),
                      child: CbnInputField(
                        label: 'Tanggal Mulai',
                        hint: 'DD Bulan YYYY',
                        controller: _startCtrl,
                        suffix: const Icon(
                          Icons.calendar_today,
                          color: AppColors.primaryDark,
                          size: 18,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    FadeInUp(
                      delay: const Duration(milliseconds: 250),
                      duration: const Duration(milliseconds: 400),
                      child: CbnInputField(
                        label: 'Tanggal Selesai',
                        hint: 'DD Bulan YYYY',
                        controller: _endCtrl,
                        suffix: const Icon(
                          Icons.calendar_today,
                          color: AppColors.primaryDark,
                          size: 18,
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                    GradientButton(text: 'Buat Sprint', onPressed: _submit),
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
