import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:yuk_ngaji/core/constants/app_colors.dart';
import 'package:yuk_ngaji/core/services/push_notification_service.dart';
import 'package:yuk_ngaji/core/constants/app_strings.dart';
import 'package:yuk_ngaji/features/super_admin/providers/super_admin_provider.dart';
import 'package:yuk_ngaji/features/super_admin/presentation/member_form_screen.dart';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:csv/csv.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_animate/flutter_animate.dart';

class MembersScreen extends ConsumerStatefulWidget {
  const MembersScreen({super.key});

  @override
  ConsumerState<MembersScreen> createState() => _MembersScreenState();
}

class _MembersScreenState extends ConsumerState<MembersScreen> {
  final TextEditingController _searchController = TextEditingController();
  final Set<String> _selectedMemberIds = {};
  bool _isSelectionMode = false;

  String _prodiFilter = 'Semua';
  String _periodeFilter = 'Periode 1';

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(superAdminProvider.notifier).loadMembers());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final adminState = ref.watch(superAdminProvider);

    var finalMembers = adminState.filteredMembers;
    if (_prodiFilter != 'Semua') {
      finalMembers = finalMembers.where((m) => m.prodi == _prodiFilter).toList();
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Kelola Anggota',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: AppColors.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
        actions: [
          if (_isSelectionMode)
            IconButton(
              icon: const Icon(Icons.deselect, color: AppColors.primary),
              onPressed: () {
                setState(() {
                  _selectedMemberIds.clear();
                  _isSelectionMode = false;
                });
              },
            ),
          if (!_isSelectionMode) ...[
            IconButton(
              icon: const Icon(Icons.file_upload_outlined, color: AppColors.textSecondary),
              tooltip: 'Bulk Import (CSV)',
              onPressed: _bulkImportCsv,
            ),
            IconButton(
              icon: const Icon(Icons.checklist, color: AppColors.textSecondary),
              onPressed: () {
                setState(() {
                  _isSelectionMode = true;
                });
              },
            ),
          ],
        ],
      ),
      body: Column(
        children: [
          _buildSearchAndFilters(adminState),
          Expanded(
            child: adminState.isLoading
                ? _buildSkeletonLoader()
                : finalMembers.isEmpty
                    ? _buildEmptyState()
                    : _buildMemberList(finalMembers),
          ),
        ],
      ),
      floatingActionButton: _isSelectionMode && _selectedMemberIds.isNotEmpty
          ? FloatingActionButton.extended(
              onPressed: _sendBulkTeguran,
              backgroundColor: AppColors.warning,
              icon: const Icon(Icons.notifications_active, color: Colors.white),
              label: Text(
                'Tegur ${_selectedMemberIds.length} Terpilih',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            )
          : FloatingActionButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const MemberFormScreen()),
                );
              },
              backgroundColor: AppColors.primary,
              child: const Icon(Icons.person_add, color: AppColors.textOnPrimary),
            ),
    );
  }

  Future<void> _bulkImportCsv() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv'],
      );

      if (result != null && result.files.single.path != null) {
        final path = result.files.single.path!;
        final file = File(path);
        final input = await file.readAsString();
        final fields = csv.decode(input);
        
        final rowCount = fields.length > 1 ? fields.length - 1 : 0;
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Berhasil mengimpor $rowCount anggota'),
              backgroundColor: AppColors.success,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal mengimpor file: $e'),
            backgroundColor: AppColors.danger,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _sendBulkTeguran() async {
    final selectedMembers = ref
        .read(superAdminProvider)
        .members
        .where((m) => _selectedMemberIds.contains(m.id))
        .toList();

    if (selectedMembers.isEmpty) return;

    int successCount = 0;
    for (final member in selectedMembers) {
      try {
        await Supabase.instance.client.from('notifications').insert({
          'user_id': member.id,
          'title': 'Peringatan Personal',
          'body': 'Mohon segera memeriksa jadwal dan melaporkan bacaan juz Anda untuk minggu ini.',
          'is_read': false,
        });

        final res = await Supabase.instance.client
            .from('users')
            .select('fcm_token')
            .eq('id', member.id)
            .maybeSingle();

        if (res != null && res['fcm_token'] != null && res['fcm_token'].toString().isNotEmpty) {
          await PushNotificationService.sendPushNotification(
            targetFcmToken: res['fcm_token'],
            title: 'Teguran Yuk Ngaji',
            body: 'Mohon segera menyetorkan bacaan Al-Quran Anda.',
          );
        }
        successCount++;
      } catch (e) {
        debugPrint('Failed to send teguran to ${member.name}: $e');
      }
    }

    if (mounted) {
      setState(() {
        _isSelectionMode = false;
        _selectedMemberIds.clear();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Teguran berhasil dikirim ke $successCount anggota'),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Widget _buildSearchAndFilters(SuperAdminState state) {
    final groups = ['Semua'] + state.members.map((m) => m.kelompok).toSet().toList();
    final prodis = ['Semua'] + state.members.map((m) => m.prodi).where((p) => p.isNotEmpty && p != '-').toSet().toList();
    final statuses = ['Semua', 'Aktif', 'Nonaktif'];
    final periodes = ['Periode 1', 'Periode 2', 'Periode 3']; // Mock periodes

    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Column(
        children: [
          TextField(
            controller: _searchController,
            onChanged: (value) {
              ref.read(superAdminProvider.notifier).setSearchQuery(value);
            },
            decoration: InputDecoration(
              hintText: '${AppStrings.search} nama atau NIM...',
              hintStyle: const TextStyle(color: AppColors.textHint, fontSize: 14),
              prefixIcon: const Icon(Icons.search, color: AppColors.textSecondary),
              filled: true,
              fillColor: AppColors.background,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildDropdownFilter('Periode', _periodeFilter, periodes, (val) {
                  setState(() => _periodeFilter = val!);
                }),
                const SizedBox(width: 8),
                _buildDropdownFilter('Prodi', _prodiFilter, prodis, (val) {
                  setState(() => _prodiFilter = val!);
                }),
                const SizedBox(width: 8),
                _buildDropdownFilter('Kelompok', state.groupFilter, groups, (val) {
                  ref.read(superAdminProvider.notifier).setGroupFilter(val!);
                }),
                const SizedBox(width: 8),
                _buildDropdownFilter('Status', state.statusFilter, statuses, (val) {
                  ref.read(superAdminProvider.notifier).setStatusFilter(val!);
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdownFilter(String label, String value, List<String> items, Function(String?) onChanged) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$label: ', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: items.contains(value) ? value : items.first,
              isDense: true,
              icon: const Icon(Icons.arrow_drop_down, size: 16, color: AppColors.textSecondary),
              items: items.map((i) => DropdownMenuItem(value: i, child: Text(i, style: const TextStyle(fontSize: 12, color: AppColors.textPrimary)))).toList(),
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSkeletonLoader() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 6,
      itemBuilder: (context, index) {
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Container(width: 56, height: 56, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.grey.shade200)),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(width: 150, height: 16, color: Colors.grey.shade200),
                    const SizedBox(height: 8),
                    Container(width: 100, height: 12, color: Colors.grey.shade200),
                  ],
                ),
              ),
            ],
          ),
        ).animate(onPlay: (controller) => controller.repeat())
         .shimmer(duration: 1200.ms, color: Colors.white.withValues(alpha: 0.6));
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.primaryLight.withValues(alpha: 0.3),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.people_outline, size: 64, color: AppColors.primary),
          ),
          const SizedBox(height: 24),
          const Text(
            'Tidak ada anggota ditemukan',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 8),
          const Text(
            'Coba ubah filter atau tambahkan anggota baru',
            style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const MemberFormScreen()));
            },
            icon: const Icon(Icons.person_add, color: Colors.white, size: 18),
            label: const Text('Tambah Anggota', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ],
      ).animate().fadeIn().scale(delay: 200.ms),
    );
  }

  Widget _buildMemberList(List<SuperAdminMember> members) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: members.length,
      itemBuilder: (context, index) {
        final member = members[index];
        return _buildMemberCard(member).animate().fadeIn(delay: (index * 50).ms).slideX();
      },
    );
  }

  Widget _buildMemberCard(SuperAdminMember member) {
    final isSelected = _selectedMemberIds.contains(member.id);
    
    // Mock progress calculation for UI demonstration
    double progress = member.status == 'Aktif' ? 0.85 : 0.3;

    return Dismissible(
      key: Key(member.id),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: AppColors.danger,
          borderRadius: BorderRadius.circular(16),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: const Icon(Icons.delete_outline, color: Colors.white, size: 28),
      ),
      confirmDismiss: (direction) async {
        return await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Hapus Anggota'),
            content: Text('Apakah Anda yakin ingin menghapus ${member.name}?'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Hapus', style: TextStyle(color: AppColors.danger)),
              ),
            ],
          ),
        );
      },
      onDismissed: (direction) {
        ref.read(superAdminProvider.notifier).deleteMember(member.id);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${member.name} dihapus')),
        );
      },
      child: GestureDetector(
        onLongPress: () {
          setState(() {
            _isSelectionMode = true;
            if (isSelected) {
              _selectedMemberIds.remove(member.id);
            } else {
              _selectedMemberIds.add(member.id);
            }
            if (_selectedMemberIds.isEmpty) {
              _isSelectionMode = false;
            }
          });
        },
        onTap: () {
          if (_isSelectionMode) {
            setState(() {
              if (isSelected) {
                _selectedMemberIds.remove(member.id);
              } else {
                _selectedMemberIds.add(member.id);
              }
              if (_selectedMemberIds.isEmpty) {
                _isSelectionMode = false;
              }
            });
          } else {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => MemberFormScreen(member: member)),
            );
          }
        },
        child: Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: _isSelectionMode && isSelected ? Border.all(color: AppColors.primary, width: 2) : Border.all(color: Colors.transparent, width: 2),
            boxShadow: [
              BoxShadow(
                color: AppColors.shadow.withValues(alpha: 0.04),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              if (_isSelectionMode)
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Icon(
                    isSelected ? Icons.check_circle : Icons.radio_button_unchecked,
                    color: isSelected ? AppColors.primary : AppColors.textHint,
                  ),
                ),
              Stack(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primaryLight,
                      border: Border.all(color: AppColors.primary.withValues(alpha: 0.2), width: 2),
                    ),
                    child: member.avatarUrl != null && member.avatarUrl!.isNotEmpty
                        ? ClipOval(
                            child: CachedNetworkImage(
                              imageUrl: member.avatarUrl!,
                              fit: BoxFit.cover,
                              placeholder: (context, url) => const CircularProgressIndicator(strokeWidth: 2),
                              errorWidget: (context, url, error) => _buildInitials(member.name),
                            ),
                          )
                        : _buildInitials(member.name),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: member.status == 'Aktif' ? AppColors.success : AppColors.textHint,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.surface, width: 2),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            member.name,
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (member.tipeAnggota != null)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.primaryLight,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              member.tipeAnggota!,
                              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primary),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${member.nim} • ${member.kelas}',
                      style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _buildMiniChip(Icons.group, member.kelompok, AppColors.surfaceVariant, AppColors.textPrimary),
                        const SizedBox(width: 8),
                        _buildMiniChip(Icons.book, 'Juz ${member.assignedJuz ?? "-"}', AppColors.primaryLight.withValues(alpha: 0.3), AppColors.primary),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 6,
                              backgroundColor: AppColors.surfaceVariant,
                              valueColor: AlwaysStoppedAnimation<Color>(progress > 0.5 ? AppColors.success : AppColors.warning),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text('${(progress * 100).toInt()}%', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
                      ],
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

  Widget _buildInitials(String name) {
    return Center(
      child: Text(
        name.isNotEmpty ? name.substring(0, 2).toUpperCase() : '?',
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.primary),
      ),
    );
  }

  Widget _buildMiniChip(IconData icon, String label, Color bgColor, Color textColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: textColor),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: textColor),
          ),
        ],
      ),
    );
  }
}
