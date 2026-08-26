import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import '../../theme/app_theme.dart';
import '../../widgets/shared_widgets.dart';

class CreateTaskScreen extends StatefulWidget {
  const CreateTaskScreen({super.key});

  @override
  State<CreateTaskScreen> createState() => _CreateTaskScreenState();
}

class _CreateTaskScreenState extends State<CreateTaskScreen> {
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _deadlineCtrl = TextEditingController(text: '15 Agustus 2026');
  String _priority = 'Medium';
  String _sprint = 'Sprint 14';
  String _assignee = 'Budi (Backend)';

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _deadlineCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (_titleCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Judul task wajib diisi!'),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Task berhasil dibuat!'),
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
                title: 'Buat Task Baru',
                subtitle: 'Form pembuatan task (TL)',
                showBack: true,
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
                  children: [
                    FadeInUp(
                      duration: const Duration(milliseconds: 400),
                      child: CbnInputField(
                        label: 'Judul Task',
                        hint: 'Masukkan judul task...',
                        controller: _titleCtrl,
                      ),
                    ),
                    const SizedBox(height: 20),
                    FadeInUp(
                      delay: const Duration(milliseconds: 100),
                      duration: const Duration(milliseconds: 400),
                      child: CbnInputField(
                        label: 'Deskripsi Task',
                        hint: 'Deskripsi lengkap task...',
                        controller: _descCtrl,
                        maxLines: 3,
                      ),
                    ),
                    const SizedBox(height: 20),
                    FadeInUp(
                      delay: const Duration(milliseconds: 150),
                      duration: const Duration(milliseconds: 400),
                      child: CbnDropdownField<String>(
                        label: 'Sprint',
                        value: _sprint,
                        items: const [
                          DropdownMenuItem(
                            value: 'Sprint 14',
                            child: Text('Sprint 14'),
                          ),
                          DropdownMenuItem(
                            value: 'Sprint 15',
                            child: Text('Sprint 15'),
                          ),
                        ],
                        onChanged: (v) =>
                            setState(() => _sprint = v ?? 'Sprint 14'),
                      ),
                    ),
                    const SizedBox(height: 20),
                    FadeInUp(
                      delay: const Duration(milliseconds: 200),
                      duration: const Duration(milliseconds: 400),
                      child: CbnDropdownField<String>(
                        label: 'Assignee',
                        value: _assignee,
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
                        onChanged: (v) =>
                            setState(() => _assignee = v ?? 'Budi (Backend)'),
                      ),
                    ),
                    const SizedBox(height: 20),
                    FadeInUp(
                      delay: const Duration(milliseconds: 250),
                      duration: const Duration(milliseconds: 400),
                      child: CbnDropdownField<String>(
                        label: 'Prioritas',
                        value: _priority,
                        items: const [
                          DropdownMenuItem(
                            value: 'High',
                            child: Text('🔴 High'),
                          ),
                          DropdownMenuItem(
                            value: 'Medium',
                            child: Text('🟡 Medium'),
                          ),
                          DropdownMenuItem(value: 'Low', child: Text('🟢 Low')),
                        ],
                        onChanged: (v) =>
                            setState(() => _priority = v ?? 'Medium'),
                      ),
                    ),
                    const SizedBox(height: 20),
                    FadeInUp(
                      delay: const Duration(milliseconds: 300),
                      duration: const Duration(milliseconds: 400),
                      child: CbnInputField(
                        label: 'Deadline',
                        hint: 'DD Bulan YYYY',
                        controller: _deadlineCtrl,
                        suffix: const Icon(
                          Icons.calendar_today,
                          color: AppColors.primaryDark,
                          size: 18,
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                    GradientButton(text: 'Buat Task', onPressed: _submit),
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
