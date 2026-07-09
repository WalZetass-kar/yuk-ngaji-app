import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yuk_ngaji/core/constants/app_colors.dart';
import 'package:yuk_ngaji/features/super_admin/providers/super_admin_provider.dart';

class JuzAssignmentScreen extends ConsumerStatefulWidget {
  const JuzAssignmentScreen({super.key});

  @override
  ConsumerState<JuzAssignmentScreen> createState() =>
      _JuzAssignmentScreenState();
}

class _JuzAssignmentScreenState extends ConsumerState<JuzAssignmentScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _selectedWeek = 1;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    Future.microtask(() {
      ref.read(superAdminProvider.notifier).loadMembers();
      ref.read(superAdminProvider.notifier).loadJuzAssignments();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final adminState = ref.watch(superAdminProvider);

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        title: Text(
          'Pembagian Juz - Minggu ke-$_selectedWeek',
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
      body: Column(
        children: [
          _buildWeekSelector(adminState),
          _buildTabBar(),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildAssignmentList(adminState),
                _buildAssignmentList(adminState),
                _buildManualAssignmentList(adminState),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildSaveButton(),
    );
  }

  Widget _buildWeekSelector(SuperAdminState adminState) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: AppColors.background,
      child: Row(
        children: [
          const Text(
            'Minggu ke-',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 80,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border),
            ),
            child: TextField(
              keyboardType: TextInputType.number,
              controller: TextEditingController(text: _selectedWeek.toString())
                ..selection = TextSelection.fromPosition(
                  TextPosition(offset: _selectedWeek.toString().length),
                ),
              decoration: const InputDecoration(
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.symmetric(vertical: 12),
              ),
              onChanged: (value) {
                final num = int.tryParse(value);
                if (num != null && num > 0) {
                  setState(() => _selectedWeek = num);
                  ref.read(superAdminProvider.notifier).setSelectedWeek(num);
                  ref.read(superAdminProvider.notifier).loadJuzAssignments();
                }
              },
            ),
          ),
          const Spacer(),
          Text(
            'Total: ${adminState.juzAssignments.length} anggota',
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      color: AppColors.background,
      child: TabBar(
        controller: _tabController,
        labelColor: AppColors.primary,
        unselectedLabelColor: AppColors.textSecondary,
        indicatorColor: AppColors.primary,
        indicatorWeight: 3,
        labelStyle: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
        tabs: const [
          Tab(text: 'Otomatis'),
          Tab(text: 'Acak'),
          Tab(text: 'Manual'),
        ],
      ),
    );
  }

  Widget _buildAssignmentList(SuperAdminState state) {
    if (state.juzAssignments.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.book, size: 64, color: AppColors.textHint),
            SizedBox(height: 16),
            Text(
              'Belum ada pembagian juz',
              style: TextStyle(fontSize: 16, color: AppColors.textSecondary),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: state.juzAssignments.length,
      itemBuilder: (context, index) {
        final assignment = state.juzAssignments[index];
        return _buildAssignmentCard(assignment);
      },
    );
  }

  Widget _buildManualAssignmentList(SuperAdminState state) {
    if (state.juzAssignments.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.edit, size: 64, color: AppColors.textHint),
            SizedBox(height: 16),
            Text(
              'Belum ada pembagian juz',
              style: TextStyle(fontSize: 16, color: AppColors.textSecondary),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: state.juzAssignments.length,
      itemBuilder: (context, index) {
        final assignment = state.juzAssignments[index];
        return _buildManualAssignmentCard(assignment);
      },
    );
  }

  Widget _buildAssignmentCard(JuzAssignment assignment) {
    Color statusColor;
    Color statusBg;

    switch (assignment.status) {
      case 'Selesai':
        statusColor = AppColors.success;
        statusBg = AppColors.successLight;
        break;
      case 'Berlangsung':
        statusColor = AppColors.warning;
        statusBg = AppColors.warningLight;
        break;
      default:
        statusColor = AppColors.textSecondary;
        statusBg = AppColors.surface;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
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
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                '${assignment.juzNumber}',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textOnPrimary,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  assignment.memberName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Juz ${assignment.juzNumber}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: statusBg,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              assignment.status,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: statusColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildManualAssignmentCard(JuzAssignment assignment) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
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
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: AppColors.primaryLight,
            child: Text(
              assignment.memberName.substring(0, 2).toUpperCase(),
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColors.textOnPrimary,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  assignment.memberName,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Juz ${assignment.juzNumber}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {
              _showEditJuzDialog(assignment);
            },
            icon: const Icon(
              Icons.edit,
              color: AppColors.primary,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }

  void _showEditJuzDialog(JuzAssignment assignment) {
    int selectedJuz = assignment.juzNumber;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Edit Juz - ${assignment.memberName}'),
        content: StatefulBuilder(
          builder: (context, setDialogState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Pilih Juz:'),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<int>(
                      value: selectedJuz,
                      isExpanded: true,
                      items: List.generate(
                        30,
                        (index) => DropdownMenuItem(
                          value: index + 1,
                          child: Text('Juz ${index + 1}'),
                        ),
                      ),
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() => selectedJuz = value);
                        }
                      },
                    ),
                  ),
                ),
              ],
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              ref
                  .read(superAdminProvider.notifier)
                  .updateJuzAssignment(
                      assignment.memberId, selectedJuz);
              Navigator.pop(context);
            },
            child: const Text(
              'Simpan',
              style: TextStyle(color: AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSaveButton() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: AppColors.background,
      child: SafeArea(
        child: SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () {
              final tab = _tabController.index;
              if (tab == 0) {
                ref.read(superAdminProvider.notifier).autoAssignJuz();
              } else if (tab == 1) {
                ref.read(superAdminProvider.notifier).randomAssignJuz();
              }
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Pembagian juz berhasil disimpan'),
                  backgroundColor: AppColors.success,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
            child: const Text(
              'Simpan Pembagian',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.textOnPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
