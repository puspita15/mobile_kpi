import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import '../../theme/app_theme.dart';
import '../../widgets/shared_widgets.dart';

class SubmitProgressScreen extends StatefulWidget {
  const SubmitProgressScreen({super.key});

  @override
  State<SubmitProgressScreen> createState() => _SubmitProgressScreenState();
}

class _SubmitProgressScreenState extends State<SubmitProgressScreen> {
  final _progressCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  String _status = 'In Progress';
  double _progressValue = 0.5;

  @override
  void dispose() {
    _progressCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Progress berhasil disubmit!'),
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
                title: 'Submit Progress',
                subtitle: 'Desain UI Login Screen',
                showBack: true,
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
                  children: [
                    FadeInUp(
                      duration: const Duration(milliseconds: 400),
                      child: CbnDropdownField<String>(
                        label: 'Status Task',
                        value: _status,
                        items: const [
                          DropdownMenuItem(
                            value: 'In Progress',
                            child: Text('In Progress'),
                          ),
                          DropdownMenuItem(
                            value: 'Review',
                            child: Text('Review'),
                          ),
                          DropdownMenuItem(value: 'Done', child: Text('Done')),
                        ],
                        onChanged: (v) =>
                            setState(() => _status = v ?? 'In Progress'),
                      ),
                    ),
                    const SizedBox(height: 20),
                    FadeInUp(
                      delay: const Duration(milliseconds: 100),
                      duration: const Duration(milliseconds: 400),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Persentase Progress',
                            style: AppTextStyles.label,
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: Slider(
                                  value: _progressValue,
                                  onChanged: (v) =>
                                      setState(() => _progressValue = v),
                                  activeColor: AppColors.primaryDark,
                                  inactiveColor: AppColors.border,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  gradient: AppGradients.primary,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  '${(_progressValue * 100).toInt()}%',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    FadeInUp(
                      delay: const Duration(milliseconds: 200),
                      duration: const Duration(milliseconds: 400),
                      child: CbnInputField(
                        label: 'Catatan Progress',
                        hint: 'Tuliskan update progress Anda...',
                        controller: _notesCtrl,
                        maxLines: 4,
                      ),
                    ),
                    const SizedBox(height: 20),
                    FadeInUp(
                      delay: const Duration(milliseconds: 300),
                      duration: const Duration(milliseconds: 400),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Upload Bukti Pekerjaan',
                            style: AppTextStyles.label,
                          ),
                          const SizedBox(height: 8),
                          Container(
                            width: double.infinity,
                            height: 100,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppColors.border,
                                width: 2,
                                style: BorderStyle.solid,
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.cloud_upload_outlined,
                                  size: 32,
                                  color: AppColors.textGray,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Tap untuk upload gambar',
                                  style: AppTextStyles.bodyGray,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 30),
                    GradientButton(text: 'Submit Progress', onPressed: _submit),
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
