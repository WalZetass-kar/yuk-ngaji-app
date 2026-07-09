import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:yuk_ngaji/core/constants/app_colors.dart';
import 'package:yuk_ngaji/features/super_admin/providers/super_admin_provider.dart';
import 'package:yuk_ngaji/features/super_admin/providers/settings_provider.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  String _hariMulai = 'Senin';
  String _hariSelesai = 'Jumat';
  String _metodePembagian = 'Otomatis';
  String _statusUpload = 'Wajib';
  final TextEditingController _namaOrgController =
      TextEditingController(text: 'Politeknik LP3I Pekanbaru');
  final TextEditingController _templateController =
      TextEditingController(
          text: 'Assalamualaikum, jadwal ngaji minggu ini sudah tersedia.');

  final List<String> _days = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final settings = ref.read(settingsProvider);
      setState(() {
        _hariMulai = settings.hariMulai;
        _hariSelesai = settings.hariSelesai;
        _metodePembagian = settings.metodePembagian;
        _statusUpload = settings.statusUpload;
        _namaOrgController.text = settings.namaOrganisasi;
        _templateController.text = settings.templateNotifikasi;
      });
    });
  }

  @override
  void dispose() {
    _namaOrgController.dispose();
    _templateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        title: const Text(
          'Pengaturan',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: AppColors.background,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildAdminManagementSection(),
            const SizedBox(height: 16),
            _buildJadwalSection(),
            const SizedBox(height: 16),
            _buildMetodeSection(),
            const SizedBox(height: 16),
            _buildUploadSection(),
            const SizedBox(height: 16),
            _buildTemplateSection(),
            const SizedBox(height: 16),
            _buildTemaSection(),
            const SizedBox(height: 16),
            _buildOrganisasiSection(),
            const SizedBox(height: 16),
            _buildLogoSection(),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saveSettings,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'Simpan Pengaturan',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textOnPrimary,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionCard({required List<Widget> children}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }

  Widget _buildJadwalSection() {
    return _buildSectionCard(
      children: [
        _buildSectionTitle('Hari Kegiatan'),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Hari Mulai',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _hariMulai,
                        isExpanded: true,
                        isDense: true,
                        items: _days
                            .map((d) =>
                                DropdownMenuItem(value: d, child: Text(d)))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _hariMulai = v);
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Hari Selesai',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _hariSelesai,
                        isExpanded: true,
                        isDense: true,
                        items: _days
                            .map((d) =>
                                DropdownMenuItem(value: d, child: Text(d)))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _hariSelesai = v);
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAdminManagementSection() {
    return _buildSectionCard(
      children: [
        _buildSectionTitle('Manajemen Super Admin & Hak Akses'),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const CircleAvatar(
            backgroundColor: AppColors.primaryLight,
            child: Icon(Icons.admin_panel_settings, color: AppColors.primary),
          ),
          title: const Text('Tambah Admin Baru', style: TextStyle(fontWeight: FontWeight.w600)),
          subtitle: const Text('Berikan hak akses super admin penuh', style: TextStyle(fontSize: 12)),
          trailing: const Icon(Icons.arrow_forward_ios, size: 16),
          onTap: () {
            _showAddAdminDialog();
          },
        ),
        const Divider(),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const CircleAvatar(
            backgroundColor: AppColors.infoLight,
            child: Icon(Icons.manage_accounts, color: AppColors.info),
          ),
          title: const Text('Pengaturan Keamanan User', style: TextStyle(fontWeight: FontWeight.w600)),
          subtitle: const Text('Reset sandi dan otentikasi global', style: TextStyle(fontSize: 12)),
          trailing: const Icon(Icons.arrow_forward_ios, size: 16),
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Buka halaman Anggota untuk mengelola user individual.')),
            );
          },
        ),
      ],
    );
  }

  Widget _buildMetodeSection() {
    return _buildSectionCard(
      children: [
        _buildSectionTitle('Metode Pembagian Juz'),
        RadioListTile<String>(
          value: 'Otomatis',
          groupValue: _metodePembagian,
          onChanged: (v) {
            if (v != null) setState(() => _metodePembagian = v);
          },
          title: const Text('Otomatis',
              style: TextStyle(fontWeight: FontWeight.w500)),
          subtitle: const Text('Sistem membagi juz secara otomatis',
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
          activeColor: AppColors.primary,
          contentPadding: EdgeInsets.zero,
        ),
        RadioListTile<String>(
          value: 'Manual',
          groupValue: _metodePembagian,
          onChanged: (v) {
            if (v != null) setState(() => _metodePembagian = v);
          },
          title: const Text('Manual',
              style: TextStyle(fontWeight: FontWeight.w500)),
          subtitle: const Text('Super admin menentukan pembagian',
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
          activeColor: AppColors.primary,
          contentPadding: EdgeInsets.zero,
        ),
      ],
    );
  }

  Widget _buildUploadSection() {
    return _buildSectionCard(
      children: [
        _buildSectionTitle('Status Upload Bukti'),
        RadioListTile<String>(
          value: 'Wajib',
          groupValue: _statusUpload,
          onChanged: (v) {
            if (v != null) setState(() => _statusUpload = v);
          },
          title: const Text('Wajib',
              style: TextStyle(fontWeight: FontWeight.w500)),
          subtitle: const Text('Anggota wajib mengunggah bukti bacaan',
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
          activeColor: AppColors.primary,
          contentPadding: EdgeInsets.zero,
        ),
        RadioListTile<String>(
          value: 'Opsional',
          groupValue: _statusUpload,
          onChanged: (v) {
            if (v != null) setState(() => _statusUpload = v);
          },
          title: const Text('Opsional',
              style: TextStyle(fontWeight: FontWeight.w500)),
          subtitle: const Text('Anggota boleh mengunggah bukti',
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
          activeColor: AppColors.primary,
          contentPadding: EdgeInsets.zero,
        ),
        RadioListTile<String>(
          value: 'Nonaktif',
          groupValue: _statusUpload,
          onChanged: (v) {
            if (v != null) setState(() => _statusUpload = v);
          },
          title: const Text('Nonaktif',
              style: TextStyle(fontWeight: FontWeight.w500)),
          subtitle: const Text('Fitur upload bukti dinonaktifkan',
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
          activeColor: AppColors.primary,
          contentPadding: EdgeInsets.zero,
        ),
      ],
    );
  }

  Widget _buildTemplateSection() {
    return _buildSectionCard(
      children: [
        _buildSectionTitle('Template Notifikasi'),
        const Text(
          'Pesan',
          style: TextStyle(
            fontSize: 13,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: _templateController,
          maxLines: 3,
          decoration: InputDecoration(
            filled: true,
            fillColor: AppColors.surface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(
                  color: AppColors.primary, width: 2),
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Gunakan placeholder berikut untuk pesan dinamis:',
          style: TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _buildPlaceholderChip('{nama_anggota}'),
            _buildPlaceholderChip('{juz_target}'),
            _buildPlaceholderChip('{periode}'),
            _buildPlaceholderChip('{tenggat_waktu}'),
          ],
        ),
      ],
    );
  }

  Widget _buildPlaceholderChip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 11,
          fontFamily: 'monospace',
          fontWeight: FontWeight.w600,
          color: AppColors.primary,
        ),
      ),
    );
  }

  Widget _buildTemaSection() {
    final colors = [
      AppColors.primary,
      AppColors.info,
      AppColors.warning,
      AppColors.danger,
      Colors.purple,
      Colors.teal,
    ];

    return _buildSectionCard(
      children: [
        _buildSectionTitle('Tema Aplikasi'),
        const Text(
          'Warna Utama',
          style: TextStyle(
            fontSize: 13,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: colors.map((color) {
            return GestureDetector(
              onTap: () {},
              child: Container(
                margin: const EdgeInsets.only(right: 10),
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: color == AppColors.primary
                      ? Border.all(color: AppColors.textPrimary, width: 3)
                      : null,
                ),
                child: color == AppColors.primary
                    ? const Icon(Icons.check,
                        size: 18, color: AppColors.textOnPrimary)
                    : null,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildOrganisasiSection() {
    return _buildSectionCard(
      children: [
        _buildSectionTitle('Informasi Organisasi'),
        const Text(
          'Nama Organisasi',
          style: TextStyle(
            fontSize: 13,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: _namaOrgController,
          decoration: InputDecoration(
            filled: true,
            fillColor: AppColors.surface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(
                  color: AppColors.primary, width: 2),
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          ),
        ),
      ],
    );
  }

  Widget _buildLogoSection() {
    return _buildSectionCard(
      children: [
        _buildSectionTitle('Logo Organisasi'),
        Container(
          width: double.infinity,
          height: 120,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppColors.border,
              style: BorderStyle.solid,
            ),
          ),
          child: const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.cloud_upload_outlined,
                  size: 36, color: AppColors.textHint),
              SizedBox(height: 8),
              Text(
                'Klik untuk mengunggah logo',
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'PNG, JPG (Maks. 2MB)',
                style: TextStyle(
                  fontSize: 11,
                  color: AppColors.textHint,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _saveSettings() {
    final newSettings = AppSettings(
      hariMulai: _hariMulai,
      hariSelesai: _hariSelesai,
      metodePembagian: _metodePembagian,
      statusUpload: _statusUpload,
      namaOrganisasi: _namaOrgController.text,
      templateNotifikasi: _templateController.text,
    );
    ref.read(settingsProvider.notifier).saveSettings(newSettings);
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Pengaturan berhasil disimpan'),
        backgroundColor: AppColors.success,
      ),
    );
  }

  void _showAddAdminDialog() {
    final nameController = TextEditingController();
    final emailController = TextEditingController();
    bool isLoading = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: const Text('Tambah Super Admin Baru', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(
                    labelText: 'Nama Lengkap',
                    prefixIcon: const Icon(Icons.person_outline),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: 'Email',
                    prefixIcon: const Icon(Icons.email_outlined),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Sandi default: YukNgaji2026!',
                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: isLoading ? null : () => Navigator.pop(context),
                child: const Text('Batal', style: TextStyle(color: AppColors.textSecondary)),
              ),
              ElevatedButton(
                onPressed: isLoading
                    ? null
                    : () async {
                        if (nameController.text.isEmpty || emailController.text.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Harap isi semua kolom')),
                          );
                          return;
                        }
                        
                        setStateDialog(() => isLoading = true);
                        try {
                          final admin = SuperAdminMember(
                            id: const Uuid().v4(),
                            name: nameController.text,
                            email: emailController.text,
                            nim: 'ADMIN',
                            prodi: 'Super Admin',
                            kelas: 'System',
                            kelompok: 'System',
                            status: 'Aktif',
                          );
                          await ref.read(superAdminProvider.notifier).addAdmin(admin);
                          if (context.mounted) {
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Super Admin berhasil ditambahkan'), backgroundColor: AppColors.success),
                            );
                          }
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Gagal: ${e.toString()}'), backgroundColor: AppColors.danger),
                            );
                          }
                        } finally {
                          if (mounted) setStateDialog(() => isLoading = false);
                        }
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: isLoading
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text('Simpan', style: TextStyle(color: Colors.white)),
              ),
            ],
          );
        },
      ),
    );
  }
}
