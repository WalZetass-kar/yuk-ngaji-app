import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:yuk_ngaji/core/constants/app_colors.dart';
import 'package:yuk_ngaji/core/models/models.dart';
import 'package:yuk_ngaji/core/widgets/app_button.dart';
import 'package:yuk_ngaji/core/widgets/app_card.dart';
import 'package:yuk_ngaji/core/widgets/status_badge.dart';
import 'package:yuk_ngaji/features/monitoring/providers/monitoring_provider.dart';

final memberDetailProvider = FutureProvider.family<AppUser?, String>((ref, userId) async {
  try {
    final client = Supabase.instance.client;
    final response = await client.from('users').select().eq('id', userId).single();
    return AppUser.fromJson(response);
  } catch (e) {
    return null;
  }
});

final memberProgressProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, userId) async {
  try {
    final client = Supabase.instance.client;
    final response = await client.from('juz_assignments').select('status, juz_number').eq('user_id', userId).order('juz_number', ascending: true);
    
    final total = response.length;
    final selesai = (response as List).where((r) => r['status'] == 'selesai' || r['status'] == 'disetujui').length;
    final persentase = total > 0 ? ((selesai / total) * 100).round() : 0;
    
    int currentJuz = 0;
    if (response.isNotEmpty) {
      currentJuz = (response.last)['juz_number'] as int;
    }
    
    return {
      'total': total,
      'selesai': selesai,
      'persentase': persentase,
      'currentJuz': currentJuz,
    };
  } catch (e) {
    return {'total': 0, 'selesai': 0, 'persentase': 0, 'currentJuz': 0};
  }
});

class MonitoringDetailScreen extends ConsumerWidget {
  final MonitoringItem item;

  const MonitoringDetailScreen({Key? key, required this.item}) : super(key: key);

  void _showCommentDialog(BuildContext context, WidgetRef ref) {
    final commentController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tambah Komentar', style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold)),
        content: TextField(
          controller: commentController,
          decoration: const InputDecoration(
            hintText: 'Masukkan komentar untuk anggota ini...',
            border: OutlineInputBorder(),
          ),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (commentController.text.trim().isEmpty) return;
              Navigator.pop(context);
              final success = await ref.read(monitoringActionProvider).updateStatus(
                item.assignmentId, 
                item.status, // keep current status
                adminNote: commentController.text.trim(),
              );
              if (success && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Komentar berhasil ditambahkan')),
                );
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  Future<void> _updateStatus(BuildContext context, WidgetRef ref, String newStatus, String successMessage) async {
    // Optionally add a note for rejection/revision
    String? note;
    if (newStatus == 'ditolak' || newStatus == 'revisi') {
      note = await _showNoteDialog(context, 'Alasan ${newStatus == 'ditolak' ? 'Penolakan' : 'Revisi'}');
      if (note == null) return; // cancelled
    }
    
    final success = await ref.read(monitoringActionProvider).updateStatus(
      item.assignmentId, 
      newStatus,
      adminNote: note,
    );
    if (success && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(successMessage)),
      );
      Navigator.pop(context); // Go back after updating
    }
  }

  Future<String?> _showNoteDialog(BuildContext context, String title) async {
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title, style: const TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold)),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'Tuliskan alasan...',
            border: OutlineInputBorder(),
          ),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, null),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Kirim'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userDetailAsync = ref.watch(memberDetailProvider(item.userId));
    final userProgressAsync = ref.watch(memberProgressProvider(item.userId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Setoran'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // User Info Card
            AppCard(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    userDetailAsync.when(
                      data: (user) => CircleAvatar(
                        radius: 40,
                        backgroundColor: AppColors.primary,
                        backgroundImage: user?.avatarUrl != null ? NetworkImage(user!.avatarUrl!) : null,
                        child: user?.avatarUrl == null
                            ? const Icon(Icons.person, size: 40, color: Colors.white)
                            : null,
                      ),
                      loading: () => const CircleAvatar(radius: 40, backgroundColor: Colors.grey),
                      error: (_, __) => const CircleAvatar(radius: 40, backgroundColor: Colors.grey, child: Icon(Icons.error)),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.name,
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          userDetailAsync.when(
                            data: (user) => Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('NIM: ${user?.nim ?? '-'}', style: const TextStyle(fontFamily: 'Poppins', color: Colors.grey)),
                                Text('Prodi: ${user?.programStudi ?? '-'}', style: const TextStyle(fontFamily: 'Poppins', color: Colors.grey)),
                              ],
                            ),
                            loading: () => const Text('Memuat data...', style: TextStyle(color: Colors.grey)),
                            error: (_, __) => const Text('Gagal memuat data', style: TextStyle(color: Colors.red)),
                          ),
                          const SizedBox(height: 8),
                          StatusBadge(status: item.status),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            
            // Progress Info
            AppCard(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Progress Halaqah', style: TextStyle(fontFamily: 'Poppins', fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    userProgressAsync.when(
                      data: (stats) => Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _buildStatItem('Target Juz', '30'),
                              _buildStatItem('Juz Saat Ini', '${stats['currentJuz']}'),
                              _buildStatItem('Progress', '${stats['persentase']}%'),
                            ],
                          ),
                          const SizedBox(height: 12),
                          LinearProgressIndicator(
                            value: stats['persentase'] / 100,
                            backgroundColor: Colors.grey[300],
                            color: AppColors.primary,
                            minHeight: 8,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ],
                      ),
                      loading: () => const Center(child: CircularProgressIndicator()),
                      error: (_, __) => const Text('Gagal memuat progress'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Submission Details
            AppCard(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Detail Setoran', style: TextStyle(fontFamily: 'Poppins', fontSize: 16, fontWeight: FontWeight.bold)),
                    const Divider(),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Juz yang Disetorkan', style: TextStyle(fontFamily: 'Poppins', fontSize: 14)),
                      trailing: Text('Juz ${item.juzNumber}', style: const TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold, fontSize: 16)),
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Waktu Setor', style: TextStyle(fontFamily: 'Poppins', fontSize: 14)),
                      trailing: Text(
                        item.completedAt != null ? _formatDate(item.completedAt!) : 'Belum disetor', 
                        style: const TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold)
                      ),
                    ),
                    if (item.adminNote != null && item.adminNote!.isNotEmpty)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Komentar Admin', style: TextStyle(fontFamily: 'Poppins', fontSize: 14)),
                        subtitle: Text(item.adminNote!, style: const TextStyle(fontFamily: 'Poppins', fontStyle: FontStyle.italic)),
                      ),
                    const SizedBox(height: 16),
                    const Text('Bukti Setoran:', style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    if (item.proofUrl != null && item.proofUrl!.isNotEmpty)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          item.proofUrl!,
                          width: double.infinity,
                          height: 250,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => Container(
                            height: 200,
                            color: Colors.grey[200],
                            child: const Center(child: Icon(Icons.broken_image, size: 50, color: Colors.grey)),
                          ),
                        ),
                      )
                    else
                      Container(
                        height: 150,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Center(child: Text('Tidak ada bukti gambar')),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Action Buttons
            const Text('Aksi Admin', style: TextStyle(fontFamily: 'Poppins', fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    text: 'Setujui',
                    onPressed: item.status == 'disetujui' ? null : () => _updateStatus(context, ref, 'disetujui', 'Setoran berhasil disetujui'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppButton(
                    text: 'Tolak',
                    isOutlined: true,
                    onPressed: () => _updateStatus(context, ref, 'ditolak', 'Setoran telah ditolak'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    text: 'Minta Revisi',
                    isOutlined: true,
                    onPressed: () => _updateStatus(context, ref, 'revisi', 'Permintaan revisi dikirim'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppButton(
                    text: 'Tambah Komentar',
                    isOutlined: true,
                    onPressed: () => _showCommentDialog(context, ref),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontFamily: 'Poppins', fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.primary)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontFamily: 'Poppins', fontSize: 12, color: Colors.grey)),
      ],
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}
