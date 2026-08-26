import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:animate_do/animate_do.dart';
import '../../theme/app_theme.dart';
import '../../widgets/shared_widgets.dart';

class SprintTaskScreen extends StatelessWidget {
  const SprintTaskScreen({super.key});

  final List<Map<String, dynamic>> _tasks = const [
    {
      'title': 'Desain UI Login Screen',
      'assignee': 'Siti',
      'priority': 'High',
      'status': 'In Progress',
      'progress': 0.7,
    },
    {
      'title': 'Integrasi API Presensi',
      'assignee': 'Budi',
      'priority': 'High',
      'status': 'In Progress',
      'progress': 0.4,
    },
    {
      'title': 'Unit testing auth module',
      'assignee': 'Dewi',
      'priority': 'Medium',
      'status': 'Review',
      'progress': 0.9,
    },
    {
      'title': 'Setup database schema',
      'assignee': 'Andi',
      'priority': 'Medium',
      'status': 'Backlog',
      'progress': 0.0,
    },
    {
      'title': 'Research API third-party',
      'assignee': 'Budi',
      'priority': 'Low',
      'status': 'Done',
      'progress': 1.0,
    },
  ];

  Color _priorityColor(String p) {
    switch (p) {
      case 'High':
        return AppColors.danger;
      case 'Medium':
        return AppColors.warning;
      default:
        return AppColors.info;
    }
  }

  Color _statusColor(String s) {
    switch (s) {
      case 'Done':
        return AppColors.success;
      case 'In Progress':
        return AppColors.primaryDark;
      case 'Review':
        return AppColors.purple;
      default:
        return AppColors.textGray;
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
                title: 'Sprint Task',
                subtitle: 'Sprint 14 | Aplikasi & Web KPI',
                showBack: true,
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
                  children: [
                    // Sprint summary card
                    FadeInDown(
                      duration: const Duration(milliseconds: 500),
                      child: Container(
                        padding: const EdgeInsets.all(18),
                        margin: const EdgeInsets.only(bottom: 20),
                        decoration: BoxDecoration(
                          gradient: AppGradients.primary,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _sprintStat(
                              'Total',
                              '${_tasks.length}',
                              Icons.list_alt,
                            ),
                            _sprintStat(
                              'Selesai',
                              '${_tasks.where((t) => t['status'] == 'Done').length}',
                              Icons.check_circle,
                            ),
                            _sprintStat(
                              'On Going',
                              '${_tasks.where((t) => t['status'] == 'In Progress').length}',
                              Icons.hourglass_top,
                            ),
                            _sprintStat(
                              'Pending',
                              '${_tasks.where((t) => t['status'] == 'Backlog').length}',
                              Icons.pause_circle,
                            ),
                          ],
                        ),
                      ),
                    ),

                    ..._tasks.asMap().entries.map((e) {
                      final task = e.value;
                      return FadeInUp(
                        delay: Duration(milliseconds: e.key * 100),
                        duration: const Duration(milliseconds: 500),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(16),
                          decoration: AppDecorations.card,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      task['title'] as String,
                                      style: AppTextStyles.body.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _priorityColor(
                                        task['priority'] as String,
                                      ).withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      task['priority'] as String,
                                      style: TextStyle(
                                        color: _priorityColor(
                                          task['priority'] as String,
                                        ),
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  const FaIcon(
                                    FontAwesomeIcons.user,
                                    size: 11,
                                    color: AppColors.textGray,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    task['assignee'] as String,
                                    style: AppTextStyles.caption,
                                  ),
                                  const Spacer(),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _statusColor(
                                        task['status'] as String,
                                      ).withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      task['status'] as String,
                                      style: TextStyle(
                                        color: _statusColor(
                                          task['status'] as String,
                                        ),
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LinearProgressIndicator(
                                  value: task['progress'] as double,
                                  minHeight: 6,
                                  backgroundColor: Colors.grey[200],
                                  valueColor: AlwaysStoppedAnimation(
                                    _statusColor(task['status'] as String),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Align(
                                alignment: Alignment.centerRight,
                                child: Text(
                                  '${((task['progress'] as double) * 100).toInt()}%',
                                  style: AppTextStyles.caption.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(context, '/create-task'),
        backgroundColor: AppColors.primaryDark,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _sprintStat(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 22),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 10),
        ),
      ],
    );
  }
}
