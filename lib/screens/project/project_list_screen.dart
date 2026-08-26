import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:animate_do/animate_do.dart';
import 'package:http/http.dart' as http;
import '../../theme/app_theme.dart';
import '../../widgets/shared_widgets.dart';
import '../../config/api_config.dart';

class ProjectListScreen extends StatefulWidget {
  const ProjectListScreen({super.key});

  @override
  State<ProjectListScreen> createState() => _ProjectListScreenState();
}

class _ProjectListScreenState extends State<ProjectListScreen> {
  List<Map<String, dynamic>> _projects = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchProjects();
  }

  Future<void> _fetchProjects() async {
    try {
      // Use 127.0.0.1 for Web/Windows, 10.0.2.2 if on Android Emulator
      // Menggunakan baseUrl dari ApiConfig dengan timeout 10 detik
      final response = await http
          .get(Uri.parse('${ApiConfig.apiUrl}/proyek'))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);

        setState(() {
          _projects = data.map((item) {
            // Transform FastAPI data to our UI format
            return {
              'id_proyek': item['id_proyek'],
              'name': item['nama_proyek'] ?? 'Tanpa Nama',
              // We don't have role returned in /api/proyek yet, so mock it for now
              'role': 'Anggota Tim',
              // Progress and Sprint can be dynamic later when connected to tasks
              'progress': 0.0,
              'status': item['status'] ?? 'Active',
              'sprint':
                  item['metodologi'] ??
                  'Unknown', // Using metodologi as a placeholder
              'deadline': item['tanggal_selesai'] ?? '-',
              'color': const Color(0xFF2196F3), // Default blue color
            };
          }).toList();
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = 'Gagal mengambil data proyek: ${response.statusCode}';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage =
            'Terjadi kesalahan koneksi. Pastikan backend FastAPI berjalan di ${ApiConfig.baseUrl}. Error: $e';
        _isLoading = false;
      });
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
                title: 'Daftar Proyek',
                subtitle: 'Proyek yang sedang berjalan',
                showBack: true,
              ),
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : _errorMessage != null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Text(
                            _errorMessage!,
                            style: const TextStyle(color: Colors.red),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      )
                    : _projects.isEmpty
                    ? const Center(child: Text("Belum ada proyek yang dibuat."))
                    : RefreshIndicator(
                        onRefresh: _fetchProjects,
                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
                          children: _projects.asMap().entries.map((e) {
                            final item = e.value;
                            return FadeInUp(
                              delay: Duration(milliseconds: e.key * 120),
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
                                          width: 12,
                                          height: 12,
                                          decoration: BoxDecoration(
                                            color: item['color'] as Color,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            item['name'] as String,
                                            style: AppTextStyles.body.copyWith(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        StatusBadge(
                                          text: item['status'] as String,
                                          color:
                                              (item['status'] as String)
                                                      .toLowerCase() ==
                                                  'aktif'
                                              ? AppColors.success
                                              : AppColors.info,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      item['role'] as String,
                                      style: AppTextStyles.bodyGray,
                                    ),
                                    const SizedBox(height: 12),
                                    Row(
                                      children: [
                                        const FaIcon(
                                          FontAwesomeIcons.rocket,
                                          size: 12,
                                          color: AppColors.textGray,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          item['sprint'] as String,
                                          style: AppTextStyles.caption,
                                        ),
                                        const SizedBox(width: 16),
                                        const FaIcon(
                                          FontAwesomeIcons.calendar,
                                          size: 12,
                                          color: AppColors.textGray,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          item['deadline'] as String,
                                          style: AppTextStyles.caption,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Progress',
                                          style: AppTextStyles.caption,
                                        ),
                                        Text(
                                          '${((item['progress'] as double) * 100).toInt()}%',
                                          style: AppTextStyles.caption.copyWith(
                                            fontWeight: FontWeight.bold,
                                            color: item['color'] as Color,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(4),
                                      child: LinearProgressIndicator(
                                        value: item['progress'] as double,
                                        minHeight: 8,
                                        backgroundColor: Colors.grey[200],
                                        valueColor: AlwaysStoppedAnimation(
                                          item['color'] as Color,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 14),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: GradientButton(
                                            text: 'Kanban',
                                            onPressed: () =>
                                                Navigator.pushNamed(
                                                  context,
                                                  '/kanban',
                                                ),
                                            height: 40,
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: OutlineButton(
                                            text: 'Submit Progress',
                                            onPressed: () =>
                                                Navigator.pushNamed(
                                                  context,
                                                  '/submit-progress',
                                                ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
