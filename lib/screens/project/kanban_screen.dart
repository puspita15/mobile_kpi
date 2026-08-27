import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:animate_do/animate_do.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:convert';
import '../../theme/app_theme.dart';
import '../../widgets/shared_widgets.dart';

class KanbanScreen extends StatefulWidget {
  const KanbanScreen({super.key});

  @override
  State<KanbanScreen> createState() => _KanbanScreenState();
}

class _KanbanScreenState extends State<KanbanScreen> {
  final Map<String, List<Map<String, dynamic>>> _columns = {
    'Backlog': [
      {
        'title': 'Setup database schema',
        'tag': 'Backend',
        'priority': 'Medium',
        'color': const Color(0xFF2196F3),
        'review_status': null,
        'review_notes': null,
        'reviewer': null,
        'reviewed_at': null,
      },
      {
        'title': 'Research API third-party',
        'tag': 'Research',
        'priority': 'Low',
        'color': const Color(0xFF9C27B0),
        'review_status': null,
        'review_notes': null,
        'reviewer': null,
        'reviewed_at': null,
      },
    ],
    'In Progress': [
      {
        'title': 'Desain UI Login Screen',
        'tag': 'Frontend',
        'priority': 'High',
        'color': const Color(0xFFFF9800),
        'review_status': null,
        'review_notes': null,
        'reviewer': null,
        'reviewed_at': null,
      },
      {
        'title': 'Integrasi API Presensi',
        'tag': 'Backend',
        'priority': 'High',
        'color': const Color(0xFF2196F3),
        'review_status': null,
        'review_notes': null,
        'reviewer': null,
        'reviewed_at': null,
      },
    ],
    'Review': [
      {
        'title': 'Unit testing auth module',
        'tag': 'Testing',
        'priority': 'Medium',
        'color': const Color(0xFF4CAF50),
        'review_status': null,
        'review_notes': null,
        'reviewer': null,
        'reviewed_at': null,
      },
    ],
    'Done': [
      {
        'title': 'Project kickoff meeting',
        'tag': 'Meeting',
        'priority': 'Low',
        'color': const Color(0xFF4CAF50),
        'review_status': null,
        'review_notes': null,
        'reviewer': null,
        'reviewed_at': null,
      },
      {
        'title': 'Setup Flutter project',
        'tag': 'Frontend',
        'priority': 'High',
        'color': const Color(0xFF4CAF50),
        'review_status': null,
        'review_notes': null,
        'reviewer': null,
        'reviewed_at': null,
      },
    ],
  };

  @override
  void initState() {
    super.initState();
    _syncReviewHistory();
  }

  Future<void> _syncReviewHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString('qa_review_history');
    if (stored == null) return;

    try {
      final decoded = jsonDecode(stored) as List<dynamic>;
      if (!mounted) return;

      setState(() {
        // Sinkronisasi review history ke task di Kanban
        for (final review in decoded) {
          final reviewMap = Map<String, dynamic>.from(review as Map);
          final taskTitle = reviewMap['title'] as String;
          final reviewStatus = reviewMap['status'] as String;
          final reviewNotes = reviewMap['notes'] as String?;
          final reviewer = reviewMap['reviewer'] as String?;
          final reviewDate = reviewMap['date'] as String?;

          // Cari task di semua kolom berdasarkan title
          for (final columnEntry in _columns.entries.toList()) {
            final columnName = columnEntry.key;
            final columnTasks = columnEntry.value;

            final taskIndex = columnTasks
                .indexWhere((task) => task['title'] == taskTitle);
            if (taskIndex >= 0) {
              final task = columnTasks[taskIndex];
              task['review_status'] = reviewStatus;
              task['review_notes'] = reviewNotes ?? '';
              task['reviewer'] = reviewer;
              task['reviewed_at'] = reviewDate;

              // Handle perubahan status berdasarkan hasil review
              if (reviewStatus == 'Diterima QA') {
                // Pindahkan ke Done jika sudah diterima
                if (columnName != 'Done') {
                  final taskToMove = columnTasks.removeAt(taskIndex);
                  _columns['Done']!.add(taskToMove);
                }
              } else if (reviewStatus == 'Perlu Perbaikan') {
                // Pindahkan ke In Progress jika ditolak
                if (columnName != 'In Progress') {
                  final taskToMove = columnTasks.removeAt(taskIndex);
                  // Cek apakah sudah ada di In Progress
                  if (!_columns['In Progress']!
                      .any((t) => t['title'] == taskTitle)) {
                    _columns['In Progress']!.add(taskToMove);
                  }
                }
              }
              break;
            }
          }
        }
      });
    } catch (e) {
      print('Error syncing review history: $e');
    }
  }

  Color _priorityColor(String priority) {
    switch (priority) {
      case 'High':
        return AppColors.danger;
      case 'Medium':
        return AppColors.warning;
      default:
        return AppColors.info;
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
                title: 'Kanban Board',
                subtitle: 'Aplikasi & Web KPI | Sprint 14',
                showBack: true,
              ),
              Expanded(
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
                  children: _columns.entries.map((col) {
                    return FadeInLeft(
                      duration: const Duration(milliseconds: 500),
                      child: _KanbanColumn(
                        title: col.key,
                        tasks: col.value,
                        priorityColor: _priorityColor,
                        onSubmit: () =>
                            Navigator.pushNamed(context, '/submit-progress'),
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
}

class _KanbanColumn extends StatelessWidget {
  final String title;
  final List<Map<String, dynamic>> tasks;
  final Color Function(String) priorityColor;
  final VoidCallback onSubmit;

  const _KanbanColumn({
    required this.title,
    required this.tasks,
    required this.priorityColor,
    required this.onSubmit,
  });

  Color _colHeaderColor() {
    switch (title) {
      case 'In Progress':
        return AppColors.primaryDark;
      case 'Review':
        return AppColors.purple;
      case 'Done':
        return AppColors.success;
      default:
        return AppColors.textGray;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 240,
      margin: const EdgeInsets.only(right: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: _colHeaderColor().withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _colHeaderColor().withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Text(
                  title,
                  style: AppTextStyles.label.copyWith(color: _colHeaderColor()),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: _colHeaderColor(),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${tasks.length}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          ...tasks.map(
            (task) {
              final hasReviewNotes =
                  task['review_status'] == 'Perlu Perbaikan' &&
                      (task['review_notes'] as String?)?.isNotEmpty == true;

              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: hasReviewNotes
                        ? AppColors.danger.withOpacity(0.3)
                        : AppColors.border,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 8,
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task['title'] as String,
                      style: AppTextStyles.body.copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: (task['color'] as Color).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            task['tag'] as String,
                            style: TextStyle(
                              color: task['color'] as Color,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: priorityColor(
                              task['priority'] as String,
                            ).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            task['priority'] as String,
                            style: TextStyle(
                              color: priorityColor(task['priority'] as String),
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    // Indikator Perlu Perbaikan
                    if (task['review_status'] == 'Perlu Perbaikan') ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.danger.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: AppColors.danger.withOpacity(0.3),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.circle,
                              size: 6,
                              color: AppColors.danger,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Perlu Perbaikan',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.danger,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    // Tombol Lihat Catatan
                    if (hasReviewNotes) ...[
                      const SizedBox(height: 8),
                      GestureDetector(
                        onTap: () => _showReviewNotes(context, task),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            vertical: 6,
                            horizontal: 10,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.info.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: AppColors.info.withOpacity(0.2),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.visibility_outlined,
                                size: 14,
                                color: AppColors.info,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Lihat Catatan',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.info,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    if (title == 'In Progress') ...[
                      const SizedBox(height: 8),
                      GestureDetector(
                        onTap: onSubmit,
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          decoration: BoxDecoration(
                            gradient: AppGradients.primary,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Center(
                            child: Text(
                              'Submit Progress',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  void _showReviewNotes(BuildContext context, Map<String, dynamic> task) {
    final reviewNotes = task['review_notes'] as String? ?? '';
    final reviewer = task['reviewer'] as String? ?? 'QA';
    final reviewedAt = task['reviewed_at'] as String? ?? '-';

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'CATATAN QA',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                    letterSpacing: 0.5,
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: const Icon(
                    Icons.close,
                    size: 24,
                    color: AppColors.textGray,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.info.withOpacity(0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.info.withOpacity(0.2),
                ),
              ),
              child: Text(
                reviewNotes,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textDark,
                  height: 1.5,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Divider(
              color: AppColors.border,
              height: 1,
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Reviewer:',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textGray,
                  ),
                ),
                Text(
                  reviewer,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textDark,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Tanggal Review:',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textGray,
                  ),
                ),
                Text(
                  reviewedAt,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textDark,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Status:',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textGray,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.danger.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'Perlu Perbaikan',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.danger,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
