import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../theme/app_theme.dart';
import '../../widgets/shared_widgets.dart';
import '../../config/api_config.dart';

class CreateProjectScreen extends StatefulWidget {
  const CreateProjectScreen({super.key});

  @override
  State<CreateProjectScreen> createState() => _CreateProjectScreenState();
}

class _CreateProjectScreenState extends State<CreateProjectScreen> {
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  String _status = 'Active';
  List<dynamic> _karyawanList = [];
  String? _selectedAnggota;

  @override
  void initState() {
    super.initState();
    _fetchKaryawan();
  }

  Future<void> _fetchKaryawan() async {
    try {
      final response = await http
          .get(Uri.parse('${ApiConfig.apiUrl}/karyawan'))
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        if (mounted) {
          setState(() {
            _karyawanList = json.decode(response.body);
          });
        }
      }
    } catch (e) {
      debugPrint('Failed to fetch karyawan: $e');
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (_nameCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nama proyek wajib diisi!'),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Proyek berhasil dibuat!'),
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
                title: 'Buat Proyek Baru',
                subtitle: 'Form pembuatan proyek (TL)',
                showBack: true,
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
                  children: [
                    FadeInUp(
                      duration: const Duration(milliseconds: 400),
                      child: CbnInputField(
                        label: 'Nama Proyek',
                        hint: 'Masukkan nama proyek...',
                        controller: _nameCtrl,
                      ),
                    ),
                    const SizedBox(height: 20),
                    FadeInUp(
                      delay: const Duration(milliseconds: 100),
                      duration: const Duration(milliseconds: 400),
                      child: CbnInputField(
                        label: 'Deskripsi Proyek',
                        hint: 'Deskripsi singkat proyek...',
                        controller: _descCtrl,
                        maxLines: 3,
                      ),
                    ),
                    const SizedBox(height: 20),
                    FadeInUp(
                      delay: const Duration(milliseconds: 150),
                      duration: const Duration(milliseconds: 400),
                      child: CbnDropdownField<String>(
                        label: 'Status Proyek',
                        value: _status,
                        items: const [
                          DropdownMenuItem(
                            value: 'Active',
                            child: Text('Active'),
                          ),
                          DropdownMenuItem(
                            value: 'On Hold',
                            child: Text('On Hold'),
                          ),
                          DropdownMenuItem(
                            value: 'Planning',
                            child: Text('Planning'),
                          ),
                        ],
                        onChanged: (v) =>
                            setState(() => _status = v ?? 'Active'),
                      ),
                    ),
                    const SizedBox(height: 20),
                    FadeInUp(
                      delay: const Duration(milliseconds: 200),
                      duration: const Duration(milliseconds: 400),
                      child: CbnDropdownField<String>(
                        label: 'Anggota Proyek Utama (Opsional)',
                        value: _selectedAnggota,
                        items: _karyawanList.map((k) {
                          return DropdownMenuItem<String>(
                            value: k['id_karyawan'].toString(),
                            child: Text(k['nama_karyawan'] ?? 'Unknown'),
                          );
                        }).toList(),
                        onChanged: (v) => setState(() => _selectedAnggota = v),
                      ),
                    ),
                    const SizedBox(height: 30),
                    GradientButton(text: 'Buat Proyek', onPressed: _submit),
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
