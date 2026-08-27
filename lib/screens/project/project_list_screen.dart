import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:animate_do/animate_do.dart';
import 'package:http/http.dart' as http;
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/shared_widgets.dart';
import '../../config/api_config.dart';

// Helper function untuk Plus Jakarta Sans font
TextStyle plusJakartaSans({
  double? fontSize,
  FontWeight? fontWeight,
  Color? color,
  double? height,
  double? letterSpacing,
}) {
  return GoogleFonts.plusJakartaSans(
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color,
    height: height,
    letterSpacing: letterSpacing,
  );
}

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
                        child: ListView.builder(
                          padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
                          itemCount: _projects.length,
                          itemBuilder: (context, index) {
                            final item = _projects[index];
                            return FadeInUp(
                              delay: Duration(milliseconds: index * 120),
                              duration: const Duration(milliseconds: 500),
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 16),
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: AppColors.border,
                                    width: 1,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.04),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Header Row: Status indicator + Project name + Badge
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
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            item['name'] as String,
                                            style: plusJakartaSans(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.textDark,
                                            ),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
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
                                    const SizedBox(height: 12),
                                    // Role / Tim member info
                                    Text(
                                      item['role'] as String,
                                      style: plusJakartaSans(
                                        fontSize: 12,
                                        color: AppColors.textGray,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    // Metode dan Deadline row
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Row(
                                            children: [
                                              const FaIcon(
                                                FontAwesomeIcons.rocket,
                                                size: 12,
                                                color: AppColors.textGray,
                                              ),
                                              const SizedBox(width: 6),
                                              Flexible(
                                                child: Text(
                                                  item['sprint'] as String,
                                                  style: plusJakartaSans(
                                                    fontSize: 11,
                                                    color: AppColors.textGray,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Row(
                                            children: [
                                              const FaIcon(
                                                FontAwesomeIcons.calendar,
                                                size: 12,
                                                color: AppColors.textGray,
                                              ),
                                              const SizedBox(width: 6),
                                              Flexible(
                                                child: Text(
                                                  item['deadline'] as String,
                                                  style: plusJakartaSans(
                                                    fontSize: 11,
                                                    color: AppColors.textGray,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 14),
                                    // Progress section
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Progress',
                                          style: plusJakartaSans(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.textDark,
                                          ),
                                        ),
                                        Text(
                                          '${((item['progress'] as double) * 100).toInt()}%',
                                          style: plusJakartaSans(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: item['color'] as Color,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(6),
                                      child: LinearProgressIndicator(
                                        value: item['progress'] as double,
                                        minHeight: 8,
                                        backgroundColor: Colors.grey[200],
                                        valueColor: AlwaysStoppedAnimation(
                                          item['color'] as Color,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    // Responsive button pair
                                    ResponsiveButtonPair(
                                      leftButtonText: 'Kanban',
                                      onLeftPressed: () =>
                                          Navigator.pushNamed(
                                            context,
                                            '/kanban',
                                          ),
                                      rightButtonText: 'Submit Progress',
                                      onRightPressed: () =>
                                          Navigator.pushNamed(
                                            context,
                                            '/submit-progress',
                                          ),
                                      height: 42,
                                      spacing: 10,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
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
