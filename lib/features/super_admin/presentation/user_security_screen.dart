import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yuk_ngaji/core/constants/app_colors.dart';
import 'package:yuk_ngaji/features/super_admin/providers/super_admin_provider.dart';

class UserSecurityScreen extends ConsumerStatefulWidget {
  const UserSecurityScreen({super.key});

  @override
  ConsumerState<UserSecurityScreen> createState() => _UserSecurityScreenState();
}

class _UserSecurityScreenState extends ConsumerState<UserSecurityScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(superAdminProvider.notifier).loadMembers();
    });
  }

  void _showGlobalActionDialog(String title, String action, VoidCallback onConfirm) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        content: Text('Apakah Anda yakin ingin melakukan aksi "$action" untuk SEMUA pengguna? Tindakan ini tidak dapat dibatalkan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              onConfirm();
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            child: const Text('Ya, Lanjutkan', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _handleUserAction(SuperAdminMember user, String action) {
    if (action == 'blokir') {
      final updatedUser = user.copyWith(status: 'Diblokir');
      ref.read(superAdminProvider.notifier).updateMember(user.id, updatedUser);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Akun ${user.name} berhasil diblokir')),
      );
    } else if (action == 'aktifkan') {
      final updatedUser = user.copyWith(status: 'Aktif');
      ref.read(superAdminProvider.notifier).updateMember(user.id, updatedUser);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Akun ${user.name} berhasil diaktifkan')),
      );
    } else if (action == 'reset_password') {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Link reset password dikirim ke email ${user.email} (Simulasi)')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(superAdminProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Keamanan User', style: TextStyle(color: AppColors.textPrimary)),
        backgroundColor: AppColors.background,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
      ),
      backgroundColor: AppColors.surface,
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: AppColors.background,
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      _showGlobalActionDialog('Reset Semua Password', 'Reset Password Global', () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Proses reset semua password dimulai (Simulasi)')),
                        );
                      });
                    },
                    icon: const Icon(Icons.lock_reset, color: Colors.white),
                    label: const Text('Reset Semua', style: TextStyle(color: Colors.white)),
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.warning),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      _showGlobalActionDialog('Paksa Ganti Password', 'Wajib Ganti Password di Login Berikutnya', () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Flag wajib ganti password diaktifkan (Simulasi)')),
                        );
                      });
                    },
                    icon: const Icon(Icons.security_update, color: Colors.white),
                    label: const Text('Paksa Ganti', style: TextStyle(color: Colors.white)),
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: state.isLoading && state.members.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: state.members.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final user = state.members[index];
                      final isBlocked = user.status == 'Diblokir';

                      return Card(
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(
                            color: isBlocked ? AppColors.danger.withOpacity(0.5) : AppColors.border,
                          ),
                        ),
                        child: ListTile(
                          title: Text(user.name, style: TextStyle(
                            fontWeight: FontWeight.bold,
                            decoration: isBlocked ? TextDecoration.lineThrough : null,
                            color: isBlocked ? AppColors.textSecondary : AppColors.textPrimary,
                          )),
                          subtitle: Text('${user.nim} • ${user.status}'),
                          trailing: PopupMenuButton<String>(
                            onSelected: (action) => _handleUserAction(user, action),
                            itemBuilder: (context) => [
                              const PopupMenuItem(
                                value: 'reset_password',
                                child: Text('Reset Password'),
                              ),
                              if (isBlocked)
                                const PopupMenuItem(
                                  value: 'aktifkan',
                                  child: Text('Aktifkan Akun', style: TextStyle(color: AppColors.success)),
                                )
                              else
                                const PopupMenuItem(
                                  value: 'blokir',
                                  child: Text('Blokir Akun', style: TextStyle(color: AppColors.danger)),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
