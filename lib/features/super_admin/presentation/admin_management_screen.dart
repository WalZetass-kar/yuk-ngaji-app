import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:yuk_ngaji/core/constants/app_colors.dart';
import 'package:yuk_ngaji/features/super_admin/providers/super_admin_provider.dart';

class AdminManagementScreen extends ConsumerStatefulWidget {
  const AdminManagementScreen({super.key});

  @override
  ConsumerState<AdminManagementScreen> createState() => _AdminManagementScreenState();
}

class _AdminManagementScreenState extends ConsumerState<AdminManagementScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(superAdminProvider.notifier).loadAdmins();
    });
  }

  void _showAddAdminDialog() {
    final nameController = TextEditingController();
    final emailController = TextEditingController();
    bool isLoading = false;
    String selectedRole = 'admin';

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: const Text('Tambah Admin Baru', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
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
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: selectedRole,
                  decoration: InputDecoration(
                    labelText: 'Level Akses',
                    prefixIcon: const Icon(Icons.admin_panel_settings),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'admin', child: Text('Admin')),
                    DropdownMenuItem(value: 'super_admin', child: Text('Super Admin')),
                  ],
                  onChanged: (val) {
                    if (val != null) setStateDialog(() => selectedRole = val);
                  },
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
                            prodi: 'Manajemen',
                            kelas: 'System',
                            kelompok: 'System',
                            status: 'Aktif',
                          );
                          // For super_admin, we could use update user role if already user,
                          // but since we are inserting a new user entirely:
                          // Modify addAdmin to accept role
                          await ref.read(superAdminProvider.notifier).addAdmin(
                            admin.copyWith(tipeAnggota: selectedRole)
                          );
                          if (context.mounted) {
                            Navigator.pop(context);
                            ref.read(superAdminProvider.notifier).loadAdmins();
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Admin berhasil ditambahkan'), backgroundColor: AppColors.success),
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

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(superAdminProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manajemen Admin', style: TextStyle(color: AppColors.textPrimary)),
        backgroundColor: AppColors.background,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
      ),
      backgroundColor: AppColors.surface,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddAdminDialog,
        icon: const Icon(Icons.add),
        label: const Text('Admin Baru'),
      ),
      body: state.isLoading && state.admins.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : state.admins.isEmpty
              ? const Center(child: Text('Belum ada data admin'))
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: state.admins.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final admin = state.admins[index];
                    final isSuper = admin.tipeAnggota == 'super_admin';
                    
                    return Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(color: AppColors.border, width: 1),
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: isSuper ? AppColors.primaryLight : AppColors.infoLight,
                          child: Icon(
                            isSuper ? Icons.admin_panel_settings : Icons.person,
                            color: isSuper ? AppColors.primary : AppColors.info,
                          ),
                        ),
                        title: Text(admin.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(admin.email ?? 'Tidak ada email'),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: isSuper ? AppColors.primary.withOpacity(0.1) : AppColors.info.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            isSuper ? 'Super Admin' : 'Admin',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: isSuper ? AppColors.primary : AppColors.info,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
