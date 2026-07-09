import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yuk_ngaji/core/constants/app_colors.dart';
import 'package:yuk_ngaji/core/constants/app_strings.dart';
import 'package:yuk_ngaji/features/super_admin/providers/super_admin_provider.dart';
import 'package:uuid/uuid.dart';

class MemberFormScreen extends ConsumerStatefulWidget {
  final SuperAdminMember? member;

  const MemberFormScreen({super.key, this.member});

  @override
  ConsumerState<MemberFormScreen> createState() => _MemberFormScreenState();
}

class _MemberFormScreenState extends ConsumerState<MemberFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _nimController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _prodiController;
  late TextEditingController _kelasController;
  late TextEditingController _kelompokController;
  String _status = 'Aktif';
  bool _isLoading = false;

  String _tipeAnggota = 'Mahasiswa';
  String _selectedProdi = 'Manajemen Informatika';

  final List<String> _prodiList = [
    'Manajemen Informatika',
    'Komputerisasi Akuntansi',
    'Administrasi Bisnis',
    'Hubungan Masyarakat'
  ];

  bool get isEditing => widget.member != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.member?.name ?? '');
    _nimController = TextEditingController(text: widget.member?.nim ?? '');
    _emailController =
        TextEditingController(text: widget.member?.email ?? '');
    _phoneController =
        TextEditingController(text: widget.member?.phone ?? '');
    _prodiController =
        TextEditingController(text: widget.member?.prodi ?? '');
    _kelasController =
        TextEditingController(text: widget.member?.kelas ?? '');
    _kelompokController =
        TextEditingController(text: widget.member?.kelompok ?? '');
    _status = widget.member?.status ?? 'Aktif';

    if (widget.member != null) {
      if (_prodiList.contains(widget.member!.prodi)) {
        _tipeAnggota = 'Mahasiswa';
        _selectedProdi = widget.member!.prodi;
      } else {
        _tipeAnggota = 'Karyawan';
      }
    } else {
      _prodiController.text = _selectedProdi;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nimController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _prodiController.dispose();
    _kelasController.dispose();
    _kelompokController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        title: Text(
          isEditing ? 'Edit Anggota' : 'Tambah Anggota',
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildFormCard(
                children: [
                  _buildTipeAnggotaDropdown(),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _nameController,
                    label: AppStrings.fullName,
                    icon: Icons.person_outline,
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Field tidak boleh kosong' : null,
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _nimController,
                    label: _tipeAnggota == 'Mahasiswa' ? AppStrings.nim : 'NIP / ID Karyawan',
                    icon: Icons.badge_outlined,
                    keyboardType: TextInputType.number,
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Field tidak boleh kosong' : null,
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _emailController,
                    label: AppStrings.email,
                    icon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _phoneController,
                    label: AppStrings.phone,
                    icon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildFormCard(
                children: [
                  if (_tipeAnggota == 'Mahasiswa')
                    _buildProdiDropdown()
                  else
                    _buildTextField(
                      controller: _prodiController,
                      label: 'Bagian / Divisi',
                      icon: Icons.work_outline,
                      validator: (v) =>
                          v == null || v.isEmpty ? 'Field tidak boleh kosong' : null,
                    ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _buildTextField(
                          controller: _kelasController,
                          label: 'Kelas',
                          icon: Icons.class_outlined,
                          validator: (v) => v == null || v.isEmpty
                              ? 'Field tidak boleh kosong'
                              : null,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildTextField(
                          controller: _kelompokController,
                          label: AppStrings.group,
                          icon: Icons.group_outlined,
                          validator: (v) => v == null || v.isEmpty
                              ? 'Field tidak boleh kosong'
                              : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildStatusDropdown(),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveMember,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: _isLoading 
                    ? const SizedBox(
                        height: 20, 
                        width: 20, 
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                      )
                    : Text(
                        isEditing ? 'Simpan Perubahan' : 'Tambah Anggota',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textOnPrimary,
                        ),
                      ),
                ),
              ),
              if (isEditing) ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Hapus Anggota'),
                          content: Text(
                              'Apakah Anda yakin ingin menghapus ${widget.member!.name}?'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Batal'),
                            ),
                            TextButton(
                              onPressed: () {
                                ref
                                    .read(superAdminProvider.notifier)
                                    .deleteMember(widget.member!.id);
                                Navigator.pop(context);
                                Navigator.pop(context);
                              },
                              child: const Text(
                                'Hapus',
                                style: TextStyle(color: AppColors.danger),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      side: const BorderSide(color: AppColors.danger),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Hapus Anggota',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.danger,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFormCard({required List<Widget> children}) {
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

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          validator: validator,
          keyboardType: keyboardType,
          maxLines: maxLines,
          decoration: InputDecoration(
            prefixIcon: Icon(icon, color: AppColors.textSecondary, size: 20),
            filled: true,
            fillColor: AppColors.surface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  const BorderSide(color: AppColors.primary, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.danger),
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
        ),
      ],
    );
  }

  Widget _buildTipeAnggotaDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Tipe Anggota',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _tipeAnggota,
              isExpanded: true,
              items: const [
                DropdownMenuItem(value: 'Mahasiswa', child: Text('Mahasiswa')),
                DropdownMenuItem(value: 'Karyawan', child: Text('Karyawan / Dosen')),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _tipeAnggota = value;
                    if (value == 'Mahasiswa') {
                      _prodiController.text = _selectedProdi;
                    } else {
                      _prodiController.text = '';
                    }
                  });
                }
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProdiDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Program Studi',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedProdi,
              isExpanded: true,
              items: _prodiList.map((prodi) {
                return DropdownMenuItem(value: prodi, child: Text(prodi));
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _selectedProdi = value;
                    _prodiController.text = value;
                  });
                }
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatusDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Status',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _status,
              isExpanded: true,
              items: const [
                DropdownMenuItem(value: 'Aktif', child: Text('Aktif')),
                DropdownMenuItem(
                    value: 'Nonaktif', child: Text('Nonaktif')),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() => _status = value);
                }
              },
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _saveMember() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() { _isLoading = true; });

    final member = SuperAdminMember(
      id: isEditing
          ? widget.member!.id
          : const Uuid().v4(),
      name: _nameController.text,
      nim: _nimController.text,
      email: _emailController.text,
      phone: _phoneController.text,
      prodi: _prodiController.text,
      kelas: _kelasController.text,
      kelompok: _kelompokController.text,
      status: _status,
      assignedJuz: widget.member?.assignedJuz,
    );

    try {
      if (isEditing) {
        await ref
            .read(superAdminProvider.notifier)
            .updateMember(member.id, member);
      } else {
        await ref.read(superAdminProvider.notifier).addMember(member);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isEditing
                ? 'Anggota berhasil diperbarui'
                : 'Anggota berhasil ditambahkan'),
            backgroundColor: AppColors.success,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal: ${e.toString().replaceAll("Exception: ", "")}'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() { _isLoading = false; });
      }
    }
  }
}
