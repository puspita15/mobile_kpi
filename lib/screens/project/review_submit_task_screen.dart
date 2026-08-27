import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../theme/app_theme.dart';
import '../../widgets/shared_widgets.dart';

class ReviewSubmitTaskScreen extends StatefulWidget {
  const ReviewSubmitTaskScreen({super.key});

  @override
  State<ReviewSubmitTaskScreen> createState() => _ReviewSubmitTaskScreenState();
}

class _ReviewSubmitTaskScreenState extends State<ReviewSubmitTaskScreen> {
  final List<Map<String, String>> _tasks = [
    {
      'title': 'Membuat fitur login',
      'reference': 'vxhxh',
      'type': 'Feature',
      'priority': 'Medium',
      'revision': 'Rev 1',
      'assignee': 'Budi',
      'project': 'Aplikasi & Web KPI',
      'description': 'Implementasi login dengan validasi akun karyawan.',
      'status': 'Menunggu Review',
    },
    {
      'title': 'Perbaiki fitur registrasi',
      'reference': 'reg-2026',
      'type': 'Bug',
      'priority': 'High',
      'revision': 'Rev 2',
      'assignee': 'Siti',
      'project': 'Aplikasi & Web KPI',
      'description': 'Perbaikan alur registrasi dan validasi form pengguna.',
      'status': 'Menunggu Review',
    },
  ];

  final List<Map<String, String>> _reviewHistory = [];

  @override
  void initState() {
    super.initState();
    _loadReviewHistory();
  }

  Future<void> _loadReviewHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString('qa_review_history');
    if (!mounted || stored == null) return;
    
    try {
      final decoded = jsonDecode(stored) as List<dynamic>;
      setState(() {
        _reviewHistory.addAll(
          decoded.map((item) => Map<String, String>.from(item as Map)),
        );
        final reviewedTitles = _reviewHistory.map((review) => review['title']);
        _tasks.removeWhere((task) => reviewedTitles.contains(task['title']));
      });
    } catch (e) {
      print('Error loading review history: $e');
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
              const CbnHeader(
                title: 'Review Submit Task',
                subtitle: 'QA Review Panel',
                showBack: true,
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
                  children: [
                    Text(
                      'Task Menunggu Review',
                      style: AppTextStyles.label.copyWith(fontSize: 15),
                    ),
                    const SizedBox(height: 12),
                    if (_tasks.isEmpty)
                      _buildEmptyState()
                    else
                      ..._tasks.asMap().entries.map(
                        (entry) => FadeInUp(
                          delay: Duration(milliseconds: entry.key * 100),
                          duration: const Duration(milliseconds: 400),
                          child: _buildTaskCard(entry.value),
                        ),
                      ),
                    const SizedBox(height: 20),
                    if (_reviewHistory.isNotEmpty) _buildHistoryCard(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTaskCard(Map<String, String> task) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: AppDecorations.card,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.description_outlined,
                color: AppColors.primaryDark,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  task['title']!,
                  style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Referensi: ${task['reference']}',
            style: AppTextStyles.bodyGray,
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              _badge(task['type']!, AppColors.primaryDark),
              _badge(task['priority']!, AppColors.warning),
              _badge(task['revision']!, AppColors.info),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: GradientButton(
              text: 'Review Task',
              height: 46,
              onPressed: () => _openReview(task),
            ),
          ),
        ],
      ),
    );
  }

  Widget _badge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: AppDecorations.card,
      child: Column(
        children: [
          const Icon(
            Icons.check_circle_outline,
            color: AppColors.success,
            size: 36,
          ),
          const SizedBox(height: 10),
          Text(
            'Tidak ada task yang menunggu review.',
            style: AppTextStyles.bodyGray,
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryCard() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Riwayat Review',
          style: AppTextStyles.label.copyWith(fontSize: 15),
        ),
        const SizedBox(height: 12),
        ..._reviewHistory.map(
          (review) => Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: AppDecorations.card,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(review['title']!, style: AppTextStyles.label),
                const SizedBox(height: 5),
                Text(
                  '${review['status']} - ${review['date']} - Reviewer: ${review['reviewer']}',
                  style: AppTextStyles.bodyGray,
                ),
                if (review['notes']!.isNotEmpty) ...[
                  const SizedBox(height: 5),
                  Text(review['notes']!, style: AppTextStyles.bodyGray),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _openReview(Map<String, String> task) async {
    final result = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => ReviewTaskScreen(task: task)),
    );
    if (!mounted || result == null) return;
    
    // Hapus task dari daftar "Menunggu Review"
    setState(() {
      _tasks.remove(task);
    });
  }
}

class ReviewTaskScreen extends StatefulWidget {
  final Map<String, String> task;
  static String lastReviewNote = '';

  const ReviewTaskScreen({super.key, required this.task});

  @override
  State<ReviewTaskScreen> createState() => _ReviewTaskScreenState();
}

class _ReviewTaskScreenState extends State<ReviewTaskScreen> {
  final _notesCtrl = TextEditingController();

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _showAcceptConfirmation() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Text('Konfirmasi Terima Task'),
        content: const Text(
          'Apakah Anda yakin ingin menerima task ini? Status akan berubah menjadi Done.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _saveReview('Diterima QA');
            },
            child: const Text('Terima'),
          ),
        ],
      ),
    );
  }

  Future<void> _showRejectDialog() async {
    final rejectCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Text('Tolak Task'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Alasan penolakan'),
            const SizedBox(height: 12),
            TextField(
              controller: rejectCtrl,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Jelaskan bagian yang perlu diperbaiki...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              if (rejectCtrl.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Alasan penolakan wajib diisi.'),
                    backgroundColor: AppColors.danger,
                  ),
                );
                return;
              }
              ReviewTaskScreen.lastReviewNote = rejectCtrl.text.trim();
              Navigator.pop(context);
              _saveReview('Perlu Perbaikan');
            },
            child: const Text('Tolak Task'),
          ),
        ],
      ),
    );
  }

  Future<void> _saveReview(String status) async {
    final prefs = await SharedPreferences.getInstance();
    final reviewer = prefs.getString('nama_karyawan') ?? 'QA';
    final reviewedAt = DateTime.now();
    final formattedDate =
        '${reviewedAt.day.toString().padLeft(2, '0')}/${reviewedAt.month.toString().padLeft(2, '0')}/${reviewedAt.year}';

    // Simpan ke SharedPreferences
    List<dynamic> reviewHistory =
        jsonDecode(prefs.getString('qa_review_history') ?? '[]');

    final newReview = {
      'title': widget.task['title'],
      'reference': widget.task['reference'],
      'type': widget.task['type'],
      'priority': widget.task['priority'],
      'revision': widget.task['revision'],
      'assignee': widget.task['assignee'],
      'project': widget.task['project'],
      'description': widget.task['description'],
      'status': status,
      'date': formattedDate,
      'reviewer': reviewer,
      'notes': ReviewTaskScreen.lastReviewNote,
    };

    reviewHistory.insert(0, newReview);
    await prefs.setString('qa_review_history', jsonEncode(reviewHistory));

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Review disimpan: $status'),
          backgroundColor: AppColors.success,
        ),
      );
      Future.delayed(const Duration(milliseconds: 700), () {
        if (mounted) Navigator.pop(context, status);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final task = widget.task;
    return Scaffold(
      body: Container(
        decoration: AppDecorations.background,
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              const CbnHeader(
                title: 'Review Task',
                subtitle: 'QA Review Panel',
                showBack: true,
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: AppDecorations.card,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            task['title']!,
                            style: AppTextStyles.heading.copyWith(fontSize: 18),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'Jenis Task: ${task['type']}',
                            style: AppTextStyles.bodyGray,
                          ),
                          Text(
                            'Priority: ${task['priority']}',
                            style: AppTextStyles.bodyGray,
                          ),
                          Text(
                            'Revision: ${task['revision']}',
                            style: AppTextStyles.bodyGray,
                          ),
                          Text(
                            'Karyawan: ${task['assignee']}',
                            style: AppTextStyles.bodyGray,
                          ),
                          Text(
                            'Project: ${task['project']}',
                            style: AppTextStyles.bodyGray,
                          ),
                          const SizedBox(height: 12),
                          Text('Deskripsi', style: AppTextStyles.label),
                          const SizedBox(height: 4),
                          Text(task['description']!, style: AppTextStyles.body),
                          const SizedBox(height: 12),
                          Text(
                            'Referensi Hasil Pekerjaan',
                            style: AppTextStyles.label,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            task['reference']!,
                            style: AppTextStyles.bodyGray,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    CbnInputField(
                      label: 'Catatan Review',
                      hint: 'Tambahkan catatan atau feedback...',
                      controller: _notesCtrl,
                      maxLines: 4,
                    ),
                    const SizedBox(height: 24),
                    GradientButton(
                      text: 'Terima Task',
                      onPressed: _showAcceptConfirmation,
                    ),
                    const SizedBox(height: 12),
                    OutlineButton(
                      text: 'Tolak Task',
                      onPressed: _showRejectDialog,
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
