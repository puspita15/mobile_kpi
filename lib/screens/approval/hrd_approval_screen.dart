import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:animate_do/animate_do.dart';
import '../../theme/app_theme.dart';
import '../../widgets/shared_widgets.dart';

class HrdApprovalScreen extends StatefulWidget {
  const HrdApprovalScreen({super.key});

  @override
  State<HrdApprovalScreen> createState() => _HrdApprovalScreenState();
}

class _HrdApprovalScreenState extends State<HrdApprovalScreen> {
  String _jenis = 'Cuti Tahunan';
  final _startCtrl = TextEditingController(text: '10 Agustus 2026');
  final _endCtrl = TextEditingController(text: '12 Agustus 2026');
  final _reasonCtrl = TextEditingController();

  @override
  void dispose() {
    _startCtrl.dispose();
    _endCtrl.dispose();
    _reasonCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (_reasonCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Alasan wajib diisi!'),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.check_circle, color: AppColors.success),
            const SizedBox(width: 8),
            const Text('Berhasil!'),
          ],
        ),
        content: Text('Pengajuan $_jenis berhasil dikirim ke HRD!'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text(
              'OK',
              style: TextStyle(
                color: AppColors.primaryDark,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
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
              CbnHeader(
                title: 'Pengajuan Cuti/Lembur',
                subtitle: 'Form pengajuan ke HRD',
                showBack: true,
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
                  children: [
                    FadeInUp(
                      duration: const Duration(milliseconds: 400),
                      child: CbnDropdownField<String>(
                        label: 'Jenis Pengajuan',
                        value: _jenis,
                        items: const [
                          DropdownMenuItem(
                            value: 'Cuti Tahunan',
                            child: Text('Cuti Tahunan'),
                          ),
                          DropdownMenuItem(
                            value: 'Cuti Sakit',
                            child: Text('Cuti Sakit'),
                          ),
                          DropdownMenuItem(
                            value: 'Lembur',
                            child: Text('Lembur'),
                          ),
                          DropdownMenuItem(
                            value: 'SPPD',
                            child: Text('SPPD (Perjalanan Dinas)'),
                          ),
                          DropdownMenuItem(
                            value: 'Cuti Bersama',
                            child: Text('Cuti Bersama'),
                          ),
                        ],
                        onChanged: (v) =>
                            setState(() => _jenis = v ?? 'Cuti Tahunan'),
                      ),
                    ),
                    const SizedBox(height: 20),
                    FadeInUp(
                      delay: const Duration(milliseconds: 100),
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
                      delay: const Duration(milliseconds: 150),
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
                    const SizedBox(height: 20),
                    FadeInUp(
                      delay: const Duration(milliseconds: 200),
                      duration: const Duration(milliseconds: 400),
                      child: CbnInputField(
                        label: 'Alasan Pengajuan',
                        hint: 'Jelaskan alasan pengajuan Anda...',
                        controller: _reasonCtrl,
                        maxLines: 4,
                      ),
                    ),
                    const SizedBox(height: 20),
                    FadeInUp(
                      delay: const Duration(milliseconds: 250),
                      duration: const Duration(milliseconds: 400),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Upload Dokumen Pendukung',
                            style: AppTextStyles.label,
                          ),
                          const SizedBox(height: 8),
                          Container(
                            width: double.infinity,
                            height: 80,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppColors.border,
                                width: 2,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const FaIcon(
                                  FontAwesomeIcons.fileArrowUp,
                                  size: 20,
                                  color: AppColors.textGray,
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  'Pilih File',
                                  style: AppTextStyles.bodyGray,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 30),
                    GradientButton(text: 'Kirim Pengajuan', onPressed: _submit),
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
