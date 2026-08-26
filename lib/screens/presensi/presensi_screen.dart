import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:animate_do/animate_do.dart';
import '../../theme/app_theme.dart';
import '../../widgets/shared_widgets.dart';

// ==================== PRESENSI FLOW ====================
// States: form -> loading -> (success | late_reason -> success)

enum PresensiStep { form, loading, lateReason, success }

class PresensiScreen extends StatefulWidget {
  const PresensiScreen({super.key});

  @override
  State<PresensiScreen> createState() => _PresensiScreenState();
}

class _PresensiScreenState extends State<PresensiScreen>
    with TickerProviderStateMixin {
  PresensiStep _step = PresensiStep.form;
  String _kategori = 'WFO';
  String _skenario = 'normal';
  String _loadingText = 'Mengambil koordinat GPS & Timestamp...';
  String _finalKpiStatus = '';
  String _finalHrdStatus = '';
  String _finalTime = '';

  final _alasanCtrl = TextEditingController();
  late AnimationController _spinController;

  @override
  void initState() {
    super.initState();
    _spinController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat();
  }

  @override
  void dispose() {
    _spinController.dispose();
    _alasanCtrl.dispose();
    super.dispose();
  }

  Future<void> _startPresensi() async {
    setState(() {
      _step = PresensiStep.loading;
      _loadingText = 'Mengambil koordinat GPS otomatis...';
    });

    await Future.delayed(const Duration(seconds: 1));
    if (!mounted) return;
    setState(() => _loadingText = 'Pengecekan Fake GPS / Mock Location...');

    await Future.delayed(const Duration(milliseconds: 1600));
    if (!mounted) return;
    setState(
      () => _loadingText = _kategori == 'WFO'
          ? 'Validasi geofencing radius kantor...'
          : 'Mode WFH/WFA aktif. Validasi radius dilewati...',
    );

    await Future.delayed(const Duration(milliseconds: 1700));
    if (!mounted) return;
    if (_skenario == 'normal') {
      setState(() => _loadingText = 'Waktu Aman. Menghitung rekap KPI...');
      await Future.delayed(const Duration(seconds: 1));
      if (!mounted) return;
      _finalize('Normal / Excellent', 'Approved (Auto Recap)');
    } else {
      setState(
        () => _loadingText = 'Status waktu: Terlambat. Menyiapkan formulir...',
      );
      await Future.delayed(const Duration(seconds: 1));
      if (!mounted) return;
      setState(() => _step = PresensiStep.lateReason);
    }
  }

  void _submitLate() {
    if (_alasanCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Alasan keterlambatan wajib diisi!')),
      );
      return;
    }
    _finalize(
      _skenario == 'justification'
          ? 'Butuh Justifikasi'
          : 'Danger / Terlambat Berat',
      'Pending Approval',
    );
  }

  void _finalize(String kpi, String hrd) {
    final now = DateTime.now();
    final h = now.hour.toString().padLeft(2, '0');
    final m = now.minute.toString().padLeft(2, '0');
    setState(() {
      _finalKpiStatus = kpi;
      _finalHrdStatus = hrd;
      _finalTime = '$h:$m WIB';
      _step = PresensiStep.success;
    });
  }

  @override
  Widget build(BuildContext context) {
    switch (_step) {
      case PresensiStep.form:
        return _buildForm();
      case PresensiStep.loading:
        return _buildLoading();
      case PresensiStep.lateReason:
        return _buildLateReason();
      case PresensiStep.success:
        return _buildSuccess();
    }
  }

  // ---- FORM SCREEN ----
  Widget _buildForm() {
    return Scaffold(
      body: Container(
        decoration: AppDecorations.background,
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              CbnHeader(
                title: 'Absensi Standar',
                subtitle: 'Pastikan GPS perangkat Anda aktif',
                showBack: true,
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FadeInUp(
                        duration: const Duration(milliseconds: 500),
                        child: CbnDropdownField<String>(
                          label: 'Kategori Kerja Hari Ini',
                          value: _kategori,
                          items: const [
                            DropdownMenuItem(
                              value: 'WFO',
                              child: Text('WFO (Work From Office)'),
                            ),
                            DropdownMenuItem(
                              value: 'WFH',
                              child: Text('WFH (Work From Home / WFA)'),
                            ),
                          ],
                          onChanged: (v) =>
                              setState(() => _kategori = v ?? 'WFO'),
                        ),
                      ),
                      const SizedBox(height: 20),
                      FadeInUp(
                        delay: const Duration(milliseconds: 100),
                        duration: const Duration(milliseconds: 500),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFCA28).withOpacity(0.15),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppColors.primaryDark.withOpacity(0.4),
                              style: BorderStyle.solid,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '🔧 Simulasi Skenario',
                                style: AppTextStyles.label.copyWith(
                                  color: Color(0xFFD84315),
                                ),
                              ),
                              const SizedBox(height: 8),
                              CbnDropdownField<String>(
                                label: '',
                                value: _skenario,
                                items: const [
                                  DropdownMenuItem(
                                    value: 'normal',
                                    child: Text('07:45 - Excellent'),
                                  ),
                                  DropdownMenuItem(
                                    value: 'justification',
                                    child: Text('08:42 - Butuh Justifikasi'),
                                  ),
                                  DropdownMenuItem(
                                    value: 'danger',
                                    child: Text(
                                      '09:05 - Danger / Terlambat Berat',
                                    ),
                                  ),
                                ],
                                onChanged: (v) =>
                                    setState(() => _skenario = v ?? 'normal'),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const Spacer(),
                      FadeInUp(
                        delay: const Duration(milliseconds: 200),
                        duration: const Duration(milliseconds: 500),
                        child: GradientButton(
                          text: 'Lakukan Presensi',
                          onPressed: _startPresensi,
                        ),
                      ),
                      const SizedBox(height: 12),
                      OutlineButton(
                        text: 'Kembali ke Beranda',
                        onPressed: () => Navigator.pop(context),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---- LOADING SCREEN ----
  Widget _buildLoading() {
    return Scaffold(
      body: Container(
        decoration: AppDecorations.background,
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                RotationTransition(
                  turns: _spinController,
                  child: Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.border, width: 6),
                    ),
                    child: Container(
                      margin: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: AppGradients.primary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                Text('Sistem Bekerja...', style: AppTextStyles.heading),
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 400),
                    child: Text(
                      _loadingText,
                      key: ValueKey(_loadingText),
                      style: AppTextStyles.bodyGray,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---- LATE REASON SCREEN ----
  Widget _buildLateReason() {
    return Scaffold(
      body: Container(
        decoration: AppDecorations.background,
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              CbnHeader(
                title: 'Presensi Terlambat',
                subtitle: _skenario == 'justification'
                    ? 'Kehadiran 08:30 - 08:59 memerlukan alasan'
                    : 'Kehadiran di atas 09:00 memerlukan validasi',
                gradient: _skenario == 'justification'
                    ? AppGradients.warning
                    : AppGradients.danger,
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      FadeInUp(
                        duration: const Duration(milliseconds: 400),
                        child: Text(
                          'Sistem mendeteksi Anda di luar jam operasional awal. Silakan isi alasan dan unggah bukti.',
                          style: AppTextStyles.bodyGray,
                        ),
                      ),
                      const SizedBox(height: 20),
                      FadeInUp(
                        delay: const Duration(milliseconds: 100),
                        duration: const Duration(milliseconds: 400),
                        child: CbnInputField(
                          label: 'Alasan Keterlambatan',
                          hint: 'Contoh: Jalanan dialihkan karena perbaikan...',
                          controller: _alasanCtrl,
                          maxLines: 4,
                        ),
                      ),
                      const SizedBox(height: 16),
                      FadeInUp(
                        delay: const Duration(milliseconds: 200),
                        duration: const Duration(milliseconds: 400),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Upload Bukti Foto',
                              style: AppTextStyles.label,
                            ),
                            const SizedBox(height: 8),
                            Container(
                              width: double.infinity,
                              height: 56,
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
                                    FontAwesomeIcons.image,
                                    size: 16,
                                    color: AppColors.textGray,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Pilih Gambar',
                                    style: AppTextStyles.bodyGray,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      GradientButton(
                        text: 'Kirim Presensi',
                        gradient: AppGradients.danger,
                        onPressed: _submitLate,
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---- SUCCESS SCREEN ----
  Widget _buildSuccess() {
    final isNormal = _skenario == 'normal';
    return Scaffold(
      body: Container(
        decoration: AppDecorations.background,
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              CbnHeader(
                title: isNormal ? 'Presensi Selesai' : 'Presensi Tertahan',
                subtitle: isNormal
                    ? 'Anda masuk tepat waktu'
                    : 'Membutuhkan validasi HRD',
                gradient: isNormal
                    ? AppGradients.success
                    : AppGradients.warning,
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      ZoomIn(
                        duration: const Duration(milliseconds: 500),
                        child: Container(
                          padding: const EdgeInsets.all(20),
                          decoration: AppDecorations.cardLarge,
                          child: Column(
                            children: [
                              _resultRow('Waktu Masuk', _finalTime),
                              const Divider(
                                color: AppColors.border,
                                height: 24,
                              ),
                              _resultRow('Kategori', _kategori),
                              const Divider(
                                color: AppColors.border,
                                height: 24,
                              ),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Status KPI',
                                    style: AppTextStyles.body.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  StatusBadge(
                                    text: _finalKpiStatus,
                                    color: isNormal
                                        ? AppColors.success
                                        : _skenario == 'justification'
                                        ? AppColors.warning
                                        : AppColors.danger,
                                  ),
                                ],
                              ),
                              const Divider(
                                color: AppColors.border,
                                height: 24,
                              ),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Status HRD',
                                    style: AppTextStyles.body.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    _finalHrdStatus,
                                    style: AppTextStyles.body.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: isNormal
                                          ? AppColors.success
                                          : AppColors.warning,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      FadeIn(
                        delay: const Duration(milliseconds: 300),
                        child: Text(
                          isNormal
                              ? 'Data presensi Anda telah terekam dan masuk rekap KPI secara otomatis.'
                              : 'Data & alasan keterlambatan Anda sedang menunggu keputusan (Approve/Reject) HRD.',
                          style: AppTextStyles.bodyGray,
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const Spacer(),
                      OutlineButton(
                        text: 'Kembali ke Beranda',
                        onPressed: () => Navigator.pushNamedAndRemoveUntil(
                          context,
                          '/home',
                          (_) => false,
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _resultRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTextStyles.body.copyWith(fontWeight: FontWeight.bold),
        ),
        Text(value, style: AppTextStyles.body),
      ],
    );
  }
}
