import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:yuk_ngaji/core/constants/app_colors.dart';
import 'package:yuk_ngaji/core/models/models.dart';
import 'package:yuk_ngaji/core/widgets/app_button.dart';
import 'package:yuk_ngaji/core/widgets/app_card.dart';
import 'package:yuk_ngaji/core/widgets/status_badge.dart';

final memberHistoryProvider = FutureProvider.family<List<WeekAssignment>, String>((ref, userId) async {
  try {
    final client = Supabase.instance.client;
    final response = await client.from('juz_assignments')
        .select()
        .eq('user_id', userId)
        .order('juz_number', ascending: true);
    
    return (response as List).map((json) => WeekAssignment.fromJson(json)).toList();
  } catch (e) {
    return [];
  }
});

class MemberDetailScreen extends ConsumerWidget {
  final AppUser user;

  const MemberDetailScreen({Key? key, required this.user}) : super(key: key);

  void _showPlaceholderMessage(BuildContext context, String action) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Aksi $action belum diimplementasikan')),
    );
  }

  Future<void> _deleteMember(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Anggota?', style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold)),
        content: Text('Apakah Anda yakin ingin menghapus ${user.name}? Tindakan ini tidak dapat dibatalkan.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true), 
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true && context.mounted) {
      try {
        final client = Supabase.instance.client;
        // In real app, might need edge function to delete auth user
        await client.from('users').delete().eq('id', user.id);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Anggota berhasil dihapus')),
        );
        Navigator.pop(context);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menghapus anggota: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(memberHistoryProvider(user.id));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Anggota'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => _showPlaceholderMessage(context, 'Edit Anggota'),
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Profile Card
            AppCard(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundColor: AppColors.primary,
                      backgroundImage: user.avatarUrl != null ? NetworkImage(user.avatarUrl!) : null,
                      child: user.avatarUrl == null
                          ? const Icon(Icons.person, size: 50, color: Colors.white)
                          : null,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      user.name,
                      style: const TextStyle(fontFamily: 'Poppins', fontSize: 22, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      user.email,
                      style: const TextStyle(fontFamily: 'Poppins', fontSize: 14, color: Colors.grey),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.secondary.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            'Kelompok ${user.kelompok.isNotEmpty ? user.kelompok : '-'}',
                            style: const TextStyle(fontFamily: 'Poppins', color: AppColors.secondary, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.green.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            'Aktif',
                            style: TextStyle(fontFamily: 'Poppins', color: Colors.green, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    )
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Academic Info
            AppCard(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Informasi Akademik', style: TextStyle(fontFamily: 'Poppins', fontSize: 16, fontWeight: FontWeight.bold)),
                    const Divider(),
                    _buildInfoRow('NIM', user.nim.isNotEmpty ? user.nim : '-'),
                    _buildInfoRow('Program Studi', user.programStudi.isNotEmpty ? user.programStudi : '-'),
                    _buildInfoRow('Kelas', user.kelas.isNotEmpty ? user.kelas : '-'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Account Management
            AppCard(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Manajemen Akun', style: TextStyle(fontFamily: 'Poppins', fontSize: 16, fontWeight: FontWeight.bold)),
                    const Divider(),
                    const SizedBox(height: 8),
                    AppButton(
                      text: 'Reset Password',
                      isOutlined: true,
                      onPressed: () => _showPlaceholderMessage(context, 'Reset Password'),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: AppButton(
                            text: 'Nonaktifkan',
                            isOutlined: true,
                            onPressed: () => _showPlaceholderMessage(context, 'Nonaktifkan Akun'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                            ),
                            onPressed: () => _deleteMember(context),
                            child: const Text('Hapus Anggota', style: TextStyle(color: Colors.white)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // History
            AppCard(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Riwayat Setoran', style: TextStyle(fontFamily: 'Poppins', fontSize: 16, fontWeight: FontWeight.bold)),
                    const Divider(),
                    historyAsync.when(
                      data: (history) {
                        if (history.isEmpty) {
                          return const Padding(
                            padding: EdgeInsets.all(16.0),
                            child: Center(child: Text('Belum ada riwayat setoran', style: TextStyle(fontFamily: 'Poppins', color: Colors.grey))),
                          );
                        }
                        return ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: history.length,
                          separatorBuilder: (context, index) => const Divider(),
                          itemBuilder: (context, index) {
                            final item = history[index];
                            return ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: CircleAvatar(
                                backgroundColor: AppColors.primary.withOpacity(0.1),
                                child: Text('${item.juzNumber}', style: const TextStyle(fontFamily: 'Poppins', color: AppColors.primary, fontWeight: FontWeight.bold)),
                              ),
                              title: Text('Juz ${item.juzNumber}', style: const TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold)),
                              subtitle: Text(
                                item.completedAt != null ? _formatDate(item.completedAt!) : '-',
                                style: const TextStyle(fontFamily: 'Poppins', fontSize: 12),
                              ),
                              trailing: StatusBadge(status: item.status),
                            );
                          },
                        );
                      },
                      loading: () => const Center(child: CircularProgressIndicator()),
                      error: (e, __) => Center(child: Text('Error: $e')),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(label, style: const TextStyle(fontFamily: 'Poppins', color: Colors.grey, fontSize: 14)),
          ),
          const Text(':', style: TextStyle(fontFamily: 'Poppins', color: Colors.grey, fontSize: 14)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(value, style: const TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w500, fontSize: 14)),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }
}
