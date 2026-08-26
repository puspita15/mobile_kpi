import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../config/api_config.dart';
import '../../theme/app_theme.dart';
import '../../widgets/shared_widgets.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _namaCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _nipCtrl = TextEditingController();
  final _posisiCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  String _existingFoto = '';

  bool _isLoading = true;
  bool _showPassword = false;

  final ImagePicker _picker = ImagePicker();
  File? _imageFile;

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  Future<void> _loadProfileData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _namaCtrl.text = prefs.getString('nama_karyawan') ?? '';
      _emailCtrl.text = prefs.getString('email') ?? '';
      _nipCtrl.text = prefs.getString('nip') ?? '';
      _posisiCtrl.text = prefs.getString('posisi') ?? '';
      _existingFoto = prefs.getString('foto_karyawan') ?? '';

      // Check if existing foto is a local file
      if (_existingFoto.isNotEmpty && !_existingFoto.startsWith('http')) {
        _imageFile = File(_existingFoto);
      }

      _isLoading = false;
    });
  }

  Future<void> _saveProfile() async {
    if (_namaCtrl.text.isEmpty || _emailCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama dan Email tidak boleh kosong')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final idKaryawan = prefs.getInt('id_karyawan') ?? 0;

      var request = http.MultipartRequest(
        'POST',
        Uri.parse('${ApiConfig.apiUrl}/karyawan/update_profile'),
      );

      request.fields['id_karyawan'] = idKaryawan.toString();
      request.fields['nama_karyawan'] = _namaCtrl.text;
      request.fields['email'] = _emailCtrl.text;
      request.fields['nip'] = _nipCtrl.text;
      request.fields['posisi'] = _posisiCtrl.text;

      if (_passwordCtrl.text.isNotEmpty) {
        request.fields['password'] = _passwordCtrl.text;
      }

      if (_imageFile != null) {
        request.files.add(
          await http.MultipartFile.fromPath('foto', _imageFile!.path),
        );
      }

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        final userData = responseData['user'];

        await prefs.setString('nama_karyawan', userData['nama_karyawan'] ?? '');
        await prefs.setString('email', userData['email'] ?? '');
        await prefs.setString('nip', userData['nip'] ?? '');
        await prefs.setString('posisi', userData['posisi'] ?? '');
        await prefs.setString('foto_karyawan', userData['foto_karyawan'] ?? '');

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Profil berhasil diperbarui')),
          );
          Navigator.pushReplacementNamed(context, '/home');
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Gagal memperbarui profil: ${response.statusCode}'),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Terjadi kesalahan koneksi: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showPickerOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Ambil dari Galeri'),
                onTap: () {
                  _pickImage(ImageSource.gallery);
                  Navigator.of(context).pop();
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Buka Kamera'),
                onTap: () {
                  _pickImage(ImageSource.camera);
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final pickedFile = await _picker.pickImage(source: source);
      if (pickedFile != null) {
        setState(() {
          _imageFile = File(pickedFile.path);
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal memilih gambar: $e')));
    }
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _emailCtrl.dispose();
    _nipCtrl.dispose();
    _posisiCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Widget _buildImagePickerBox() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Foto Karyawan', style: AppTextStyles.label),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: _showPickerOptions,
          child: Container(
            width: double.infinity,
            height: 180,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border, width: 2),
            ),
            child: _imageFile != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.file(
                      _imageFile!,
                      fit: BoxFit.cover,
                      width: double.infinity,
                    ),
                  )
                : (_existingFoto.startsWith('http')
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.network(
                            _existingFoto,
                            fit: BoxFit.cover,
                            width: double.infinity,
                            errorBuilder: (c, e, s) => _buildPlaceholder(),
                          ),
                        )
                      : (_existingFoto.startsWith('/uploads')
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.network(
                                  '${ApiConfig.baseUrl}$_existingFoto',
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                  errorBuilder: (c, e, s) =>
                                      _buildPlaceholder(),
                                ),
                              )
                            : _buildPlaceholder())),
          ),
        ),
      ],
    );
  }

  Widget _buildPlaceholder() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.add_a_photo, size: 40, color: AppColors.textGray),
        const SizedBox(height: 8),
        Text('Ketuk untuk memilih foto', style: AppTextStyles.bodyGray),
      ],
    );
  }

  Widget _getAvatarImage() {
    if (_imageFile != null) {
      return Image.file(
        _imageFile!,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) =>
            const Icon(Icons.person, size: 50),
      );
    }
    if (_existingFoto.startsWith('http')) {
      return Image.network(
        _existingFoto,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) =>
            const Icon(Icons.person, size: 50),
      );
    }
    if (_existingFoto.startsWith('/uploads')) {
      return Image.network(
        '${ApiConfig.baseUrl}$_existingFoto',
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) =>
            const Icon(Icons.person, size: 50),
      );
    }
    return Image.asset(
      'assets/images/avatar.png',
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) =>
          const Icon(Icons.person, size: 50),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profil'),
        backgroundColor: AppColors.primaryDark,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(4),
                    child: ClipOval(child: _getAvatarImage()),
                  ),
                  const SizedBox(height: 30),
                  CbnInputField(
                    label: 'Nama Karyawan',
                    hint: 'Masukkan Nama',
                    controller: _namaCtrl,
                  ),
                  const SizedBox(height: 20),
                  CbnInputField(
                    label: 'Email',
                    hint: 'Masukkan Email',
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 20),
                  CbnInputField(
                    label: 'NIP',
                    hint: 'Masukkan NIP',
                    controller: _nipCtrl,
                  ),
                  const SizedBox(height: 20),
                  CbnInputField(
                    label: 'Posisi',
                    hint: 'Masukkan Posisi',
                    controller: _posisiCtrl,
                  ),
                  const SizedBox(height: 20),
                  CbnInputField(
                    label: 'Password Baru',
                    hint: 'Masukkan Password (opsional)',
                    controller: _passwordCtrl,
                    obscure: !_showPassword,
                    suffix: IconButton(
                      icon: Icon(
                        _showPassword ? Icons.visibility_off : Icons.visibility,
                        color: AppColors.textGray,
                      ),
                      onPressed: () =>
                          setState(() => _showPassword = !_showPassword),
                    ),
                  ),
                  const SizedBox(height: 20),
                  _buildImagePickerBox(),
                  const SizedBox(height: 40),
                  GradientButton(
                    text: 'Simpan Profil',
                    onPressed: _saveProfile,
                  ),
                ],
              ),
            ),
    );
  }
}
