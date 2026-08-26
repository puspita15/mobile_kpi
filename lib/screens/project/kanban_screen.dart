import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:animate_do/animate_do.dart';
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
      },
      {
        'title': 'Research API third-party',
        'tag': 'Research',
        'priority': 'Low',
        'color': const Color(0xFF9C27B0),
      },
    ],
    'In Progress': [
      {
        'title': 'Desain UI Login Screen',
        'tag': 'Frontend',
        'priority': 'High',
        'color': const Color(0xFFFF9800),
      },
      {
        'title': 'Integrasi API Presensi',
        'tag': 'Backend',
        'priority': 'High',
        'color': const Color(0xFF2196F3),
      },
    ],
    'Review': [
      {
        'title': 'Unit testing auth module',
        'tag': 'Testing',
        'priority': 'Medium',
        'color': const Color(0xFF4CAF50),
      },
    ],
    'Done': [
      {
        'title': 'Project kickoff meeting',
        'tag': 'Meeting',
        'priority': 'Low',
        'color': const Color(0xFF4CAF50),
      },
      {
        'title': 'Setup Flutter project',
        'tag': 'Frontend',
        'priority': 'High',
        'color': const Color(0xFF4CAF50),
      },
    ],
  };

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
            (task) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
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
            ),
          ),
        ],
      ),
    );
  }
}
