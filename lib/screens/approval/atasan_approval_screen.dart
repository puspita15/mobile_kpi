import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:animate_do/animate_do.dart';
import '../../theme/app_theme.dart';
import '../../widgets/shared_widgets.dart';

class AtasanApprovalScreen extends StatefulWidget {
  const AtasanApprovalScreen({super.key});

  @override
  State<AtasanApprovalScreen> createState() => _AtasanApprovalScreenState();
}

class _AtasanApprovalScreenState extends State<AtasanApprovalScreen> {
  final List<Map<String, dynamic>> _requests = [
    {
      'name': 'Siti Rahayu',
      'type': 'Cuti Tahunan',
      'dates': '10 - 12 Agustus 2026',
      'reason': 'Keperluan keluarga',
      'status': 'Pending',
      'avatar': '👩',
    },
    {
      'name': 'Budi Santoso',
      'type': 'Cuti Sakit',
      'dates': '08 Agustus 2026',
      'reason': 'Demam dan tidak enak badan',
      'status': 'Pending',
      'avatar': '👨',
    },
    {
      'name': 'Dewi Ratnasari',
      'type': 'Lembur',
      'dates': '07 Agustus 2026',
      'reason': 'Penyelesaian fitur payment',
      'status': 'Approved',
      'avatar': '👩',
    },
  ];

  void _handleAction(int index, bool approved) {
    setState(() {
      _requests[index] = Map.from(_requests[index])
        ..['status'] = approved ? 'Approved' : 'Rejected';
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(approved ? 'Request disetujui!' : 'Request ditolak!'),
        backgroundColor: approved ? AppColors.success : AppColors.danger,
      ),
    );
  }

  Color _statusColor(String s) {
    switch (s) {
      case 'Approved':
        return AppColors.success;
      case 'Rejected':
        return AppColors.danger;
      default:
        return AppColors.warning;
    }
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
                title: 'Approval Atasan',
                subtitle: 'Permintaan Cuti & Lembur',
                showBack: true,
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
                  children: _requests.asMap().entries.map((e) {
                    final i = e.key;
                    final item = e.value;
                    final isPending = item['status'] == 'Pending';
                    return FadeInUp(
                      delay: Duration(milliseconds: i * 120),
                      duration: const Duration(milliseconds: 500),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.all(18),
                        decoration: AppDecorations.card,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryLight.withOpacity(
                                      0.2,
                                    ),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Center(
                                    child: Text(
                                      item['avatar'] as String,
                                      style: const TextStyle(fontSize: 22),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item['name'] as String,
                                        style: AppTextStyles.body.copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AppColors.primaryDark
                                                  .withOpacity(0.1),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: Text(
                                              item['type'] as String,
                                              style: AppTextStyles.caption
                                                  .copyWith(
                                                    color:
                                                        AppColors.primaryDark,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _statusColor(
                                      item['status'] as String,
                                    ).withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    item['status'] as String,
                                    style: AppTextStyles.caption.copyWith(
                                      color: _statusColor(
                                        item['status'] as String,
                                      ),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const Divider(color: AppColors.border, height: 20),
                            _detailRow(
                              FontAwesomeIcons.calendar,
                              'Tanggal',
                              item['dates'] as String,
                            ),
                            const SizedBox(height: 8),
                            _detailRow(
                              FontAwesomeIcons.noteSticky,
                              'Alasan',
                              item['reason'] as String,
                            ),
                            if (isPending) ...[
                              const SizedBox(height: 14),
                              Row(
                                children: [
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () => _handleAction(i, true),
                                      child: Container(
                                        height: 40,
                                        decoration: BoxDecoration(
                                          color: AppColors.success.withOpacity(
                                            0.1,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                          border: Border.all(
                                            color: AppColors.success,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            const FaIcon(
                                              FontAwesomeIcons.check,
                                              size: 14,
                                              color: AppColors.success,
                                            ),
                                            const SizedBox(width: 6),
                                            Text(
                                              'Setujui',
                                              style: AppTextStyles.label
                                                  .copyWith(
                                                    color: AppColors.success,
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () => _handleAction(i, false),
                                      child: Container(
                                        height: 40,
                                        decoration: BoxDecoration(
                                          color: AppColors.danger.withOpacity(
                                            0.1,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                          border: Border.all(
                                            color: AppColors.danger,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            const FaIcon(
                                              FontAwesomeIcons.xmark,
                                              size: 14,
                                              color: AppColors.danger,
                                            ),
                                            const SizedBox(width: 6),
                                            Text(
                                              'Tolak',
                                              style: AppTextStyles.label
                                                  .copyWith(
                                                    color: AppColors.danger,
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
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

  Widget _detailRow(FaIconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FaIcon(icon, size: 12, color: AppColors.textGray),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: AppTextStyles.caption.copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.textDark,
          ),
        ),
        Expanded(child: Text(value, style: AppTextStyles.caption)),
      ],
    );
  }
}
